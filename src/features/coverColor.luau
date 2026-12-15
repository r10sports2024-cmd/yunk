return function(env)
	local floor, max, min, abs, ceil, sqrt = math.floor, math.max, math.min, math.abs, math.ceil, math.sqrt
	local sbyte, sfind, ssub, sgsub = string.byte, string.find, string.sub, string.gsub
	local extract, band = bit32.extract, bit32.band

	local CACHE_FILE = "Yunk/cover_colors.json"
	local MAX_MCUS = 6000
	local BUDGET = 0.0035
	local BINS = 36

	local P2 = {}
	for i = 0, 32 do P2[i] = 2 ^ i end

	local U = {}
	local J = {}
	local K = {}
	local St = { mem = {}, disk = nil, pending = {} }

	function U.call(f, ...)
		if type(f) ~= "function" then return false, nil end
		return pcall(f, ...)
	end

	function U.normPath(p)
		if type(p) ~= "string" or p == "" then return nil end
		p = sgsub(p, "\\", "/")
		if sfind(p, "://", 1, true) then
			local i = sfind(p, "Yunk/", 1, true)
			if not i then
				local f = type(_G._nv_assetFile) == "function" and _G._nv_assetFile(p) or nil
				if type(f) ~= "string" or sfind(f, "://", 1, true) then return nil end
				return (sgsub(f, "\\", "/"))
			end
			p = ssub(p, i)
		end
		return p
	end

	function U.wrap(s)
		if type(buffer) == "table" and type(buffer.fromstring) == "function" then
			local ok, b = pcall(buffer.fromstring, s)
			if ok and b then return b, buffer.readu8, buffer.len(b) end
		end
		return s, function(str, i) return sbyte(str, i + 1) or 0 end, #s
	end

	function U.yielder()
		local t0 = os.clock()
		return function()
			if os.clock() - t0 > BUDGET then
				task.wait()
				t0 = os.clock()
			end
		end
	end

	function U.http()
		local ok, hs = pcall(function() return game:GetService("HttpService") end)
		if ok then return hs end
		return nil
	end

	function U.loadDisk()
		if St.disk then return St.disk end
		St.disk = {}
		local okF, exists = U.call(isfile, CACHE_FILE)
		if not okF or not exists then return St.disk end
		local okR, txt = U.call(readfile, CACHE_FILE)
		local hs = U.http()
		if okR and type(txt) == "string" and hs then
			local okD, t = pcall(function() return hs:JSONDecode(txt) end)
			if okD and type(t) == "table" and type(t.items) == "table" then St.disk = t.items end
		end
		return St.disk
	end

	function U.saveDisk()
		local hs = U.http()
		if not hs or not St.disk then return end
		local okE, txt = pcall(function() return hs:JSONEncode({ v = 1, items = St.disk }) end)
		if okE then U.call(writefile, CACHE_FILE, txt) end
	end

	function U.c255(x)
		return min(255, max(0, floor(x * 255 + 0.5)))
	end

	function U.pack(res)
		local a, m = res.accent, res.average
		return { U.c255(a.R), U.c255(a.G), U.c255(a.B), U.c255(m.R), U.c255(m.G), U.c255(m.B), res.dark and 1 or 0 }
	end

	function U.unpack(t)
		if type(t) ~= "table" or #t < 7 then return nil end
		for i = 1, 7 do if type(t[i]) ~= "number" then return nil end end
		return {
			accent = Color3.fromRGB(t[1], t[2], t[3]),
			average = Color3.fromRGB(t[4], t[5], t[6]),
			dark = t[7] == 1,
		}
	end

	function J.dqt(ctx, s, e)
		local data, rd = ctx.data, ctx.rd
		while s < e do
			local pqtq = rd(data, s)
			local pq, tq = pqtq // 16, pqtq % 16
			if pq == 0 then
				ctx.q[tq] = rd(data, s + 1)
				s += 65
			else
				ctx.q[tq] = rd(data, s + 1) * 256 + rd(data, s + 2)
				s += 129
			end
		end
	end

	function J.buildHuff(counts, vals)
		local lut, maxcode, mincode, valptr = {}, {}, {}, {}
		local code, k = 0, 1
		for l = 1, 16 do
			mincode[l] = code
			valptr[l] = k
			for _ = 1, counts[l] do
				if l <= 9 then
					local sh = P2[9 - l]
					local entry = l * 256 + vals[k]
					for p = code * sh, (code + 1) * sh - 1 do lut[p + 1] = entry end
				end
				k += 1
				code += 1
			end
			maxcode[l] = counts[l] > 0 and code - 1 or -1
			code *= 2
		end
		return { lut = lut, maxcode = maxcode, mincode = mincode, valptr = valptr, vals = vals }
	end

	function J.dht(ctx, s, e)
		local data, rd = ctx.data, ctx.rd
		while s < e do
			local tcth = rd(data, s)
			local counts, total = {}, 0
			for i = 1, 16 do
				counts[i] = rd(data, s + i)
				total += counts[i]
			end
			local vals = {}
			for i = 1, total do vals[i] = rd(data, s + 16 + i) end
			local h = J.buildHuff(counts, vals)
			if tcth // 16 == 0 then ctx.dc[tcth % 16] = h else ctx.ac[tcth % 16] = h end
			s += 17 + total
		end
	end

	function J.sof(ctx, s, marker)
		local data, rd = ctx.data, ctx.rd
		ctx.prec = rd(data, s)
		ctx.h = rd(data, s + 1) * 256 + rd(data, s + 2)
		ctx.w = rd(data, s + 3) * 256 + rd(data, s + 4)
		local nc = rd(data, s + 5)
		if ctx.w == 0 or ctx.h == 0 or (nc ~= 1 and nc ~= 3) then return false end
		ctx.prog = marker == 0xC2
		local comps, hmax, vmax = {}, 1, 1
		for i = 1, nc do
			local o = s + 6 + (i - 1) * 3
			local hv = rd(data, o + 1)
			local c = { id = rd(data, o), h = hv // 16, v = hv % 16, tq = rd(data, o + 2), pred = 0, dcs = {}, done = false }
			if nc == 1 then c.h, c.v = 1, 1 end
			if c.h < 1 or c.v < 1 then return false end
			hmax, vmax = max(hmax, c.h), max(vmax, c.v)
			comps[i] = c
		end
		ctx.hmax, ctx.vmax = hmax, vmax
		ctx.mcuX = ceil(ctx.w / (8 * hmax))
		ctx.mcuY = ceil(ctx.h / (8 * vmax))
		for i = 1, nc do
			local c = comps[i]
			c.bw = ctx.mcuX * c.h
			c.bwN = ceil(ceil(ctx.w * c.h / hmax) / 8)
			c.bhN = ceil(ceil(ctx.h * c.v / vmax) / 8)
		end
		ctx.comps = comps
		return true
	end

	function J.scan(ctx, sc, p0, dcOnly, Al)
		local data, rd, len = ctx.data, ctx.rd, ctx.len
		local yield = ctx.yield
		local pos, bb, bc, hitM = p0, 0, 0, false

		local function fill()
			while bc <= 24 do
				local b = 0
				if not hitM and pos < len then
					b = rd(data, pos)
					if b == 0xFF then
						local n = (pos + 1 < len) and rd(data, pos + 1) or 0xD9
						if n == 0 then
							pos += 2
						else
							hitM = true
							b = 0
						end
					else
						pos += 1
					end
				end
				bb = band(bb, 0xFFFFFF) * 256 + b
				bc += 8
			end
		end

		local function huff(h)
			if bc < 16 then fill() end
			local e = h.lut[extract(bb, bc - 9, 9) + 1]
			if e then
				bc -= e // 256
				return e % 256
			end
			local maxc = h.maxcode
			for l = 10, 16 do
				local c = extract(bb, bc - l, l)
				if c <= maxc[l] then
					bc -= l
					return h.vals[h.valptr[l] + c - h.mincode[l]]
				end
			end
			error("bad huffman code")
		end

		local mult = P2[Al or 0]
		local function block(c)
			local t = huff(c.dch)
			local pred = c.pred
			if t > 0 then
				if bc < t then fill() end
				bc -= t
				local v = extract(bb, bc, t)
				if v < P2[t - 1] then v = v - P2[t] + 1 end
				pred += v
				c.pred = pred
			end
			if not dcOnly then
				local ac = c.ach
				local k = 1
				while k < 64 do
					local rs = huff(ac)
					local s = rs % 16
					if s == 0 then
						if rs == 0xF0 then k += 16 else break end
					else
						k += rs // 16 + 1
						if bc < s then fill() end
						bc -= s
					end
				end
			end
			return pred * mult
		end

		local nsc = #sc
		local function restart()
			bb, bc, hitM = 0, 0, false
			while pos + 1 < len do
				if rd(data, pos) == 0xFF then
					local n = rd(data, pos + 1)
					if n >= 0xD0 and n <= 0xD7 then
						pos += 2
						break
					elseif n ~= 0 and n ~= 0xFF then
						break
					end
				end
				pos += 1
			end
			for i = 1, nsc do sc[i].pred = 0 end
		end

		local ri = ctx.ri or 0
		local todo = ri
		local cnt = 0
		if nsc > 1 then
			for my = 0, ctx.mcuY - 1 do
				for mx = 0, ctx.mcuX - 1 do
					if ri > 0 then
						if todo == 0 then restart(); todo = ri end
						todo -= 1
					end
					for i = 1, nsc do
						local c = sc[i]
						local dcs, bw, ch = c.dcs, c.bw, c.h
						for v = 0, c.v - 1 do
							local base = (my * c.v + v) * bw + mx * ch + 1
							for h = 0, ch - 1 do dcs[base + h] = block(c) end
						end
					end
					cnt += 1
					if cnt % 4 == 0 then yield() end
				end
			end
		else
			local c = sc[1]
			local dcs, bw = c.dcs, c.bw
			for by = 0, c.bhN - 1 do
				for bx = 0, c.bwN - 1 do
					if ri > 0 then
						if todo == 0 then restart(); todo = ri end
						todo -= 1
					end
					dcs[by * bw + bx + 1] = block(c)
					cnt += 1
					if cnt % 8 == 0 then yield() end
				end
			end
		end
		for i = 1, nsc do sc[i].done = true end
		return pos
	end

	function J.skipEntropy(ctx, p)
		local data, rd, len = ctx.data, ctx.rd, ctx.len
		while p + 1 < len do
			if rd(data, p) == 0xFF then
				local n = rd(data, p + 1)
				if n ~= 0 and n ~= 0xFF and (n < 0xD0 or n > 0xD7) then return p end
			end
			p += 1
		end
		return len
	end

	function J.sos(ctx, s, e)
		local data, rd = ctx.data, ctx.rd
		if not ctx.comps then error("SOS before SOF") end
		local ns = rd(data, s)
		local sc = {}
		for i = 1, ns do
			local cid, tdta = rd(data, s + 1 + (i - 1) * 2), rd(data, s + 2 + (i - 1) * 2)
			local comp
			for _, c in ctx.comps do if c.id == cid then comp = c end end
			if not comp then error("bad scan component") end
			comp.dch = ctx.dc[tdta // 16]
			comp.ach = ctx.ac[tdta % 16]
			sc[i] = comp
		end
		local o = s + 1 + ns * 2
		local Ss, _Se, AhAl = rd(data, o), rd(data, o + 1), rd(data, o + 2)
		local Ah, Al = AhAl // 16, AhAl % 16
		local want
		if ctx.prog then
			want = Ss == 0 and Ah == 0
		else
			want = true
		end
		if want then
			for i = 1, ns do
				local c = sc[i]
				if c.done then want = false end
				if not c.dch or (not ctx.prog and not c.ach) then error("missing huffman table") end
			end
		end
		if not want then return J.skipEntropy(ctx, e) end
		for i = 1, ns do
			local c = sc[i]
			c.pred = 0
			c.q0 = ctx.q[c.tq]
			if not c.q0 then error("missing quant table") end
		end
		local p = J.scan(ctx, sc, e, ctx.prog, ctx.prog and Al or 0)
		return J.skipEntropy(ctx, p)
	end

	function J.allDone(ctx)
		for _, c in ctx.comps do if not c.done then return false end end
		return true
	end

	function J.decode(data, rd, len, yield)
		if len < 4 or rd(data, 0) ~= 0xFF or rd(data, 1) ~= 0xD8 then return nil end
		local ctx = { data = data, rd = rd, len = len, q = {}, dc = {}, ac = {}, ri = 0, yield = yield, adobe = nil }
		local p = 2
		while p + 3 < len do
			if rd(data, p) ~= 0xFF then
				p += 1
				continue
			end
			local m = rd(data, p + 1)
			if m == 0xFF then
				p += 1
				continue
			end
			if m == 0xD9 then break end
			if m == 0 or m == 0x01 or (m >= 0xD0 and m <= 0xD7) then
				p += 2
				continue
			end
			local L = rd(data, p + 2) * 256 + rd(data, p + 3)
			local s, e = p + 4, p + 2 + L
			if L < 2 or e > len then return nil end
			if m == 0xDB then
				J.dqt(ctx, s, e)
			elseif m == 0xC4 then
				J.dht(ctx, s, e)
			elseif m == 0xC0 or m == 0xC1 or m == 0xC2 then
				if ctx.comps or not J.sof(ctx, s, m) then return nil end
			elseif (m >= 0xC3 and m <= 0xCF) and m ~= 0xC4 and m ~= 0xC8 and m ~= 0xCC then
				return nil
			elseif m == 0xDD then
				ctx.ri = rd(data, s) * 256 + rd(data, s + 1)
			elseif m == 0xEE and L >= 14 then
				if rd(data, s) == 0x41 and rd(data, s + 1) == 0x64 and rd(data, s + 2) == 0x6F then
					ctx.adobe = rd(data, s + 11)
				end
			elseif m == 0xDA then
				p = J.sos(ctx, s, e)
				if J.allDone(ctx) then return ctx end
				continue
			end
			p = e
		end
		if ctx.comps and ctx.comps[1].done then return ctx end
		return nil
	end

	function K.hsv(r, g, b)
		local mx, mn = max(r, g, b), min(r, g, b)
		local d = mx - mn
		local h = 0
		if d > 1e-9 then
			if mx == r then
				h = ((g - b) / d) % 6
			elseif mx == g then
				h = (b - r) / d + 2
			else
				h = (r - g) / d + 4
			end
			h /= 6
		end
		return h, mx > 0 and d / mx or 0, mx
	end

	function K.rgb(h, s, v)
		h = (h % 1) * 6
		local i = floor(h)
		local f = h - i
		local p, q, t = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))
		if i == 0 then return v, t, p
		elseif i == 1 then return q, v, p
		elseif i == 2 then return p, v, t
		elseif i == 3 then return p, q, v
		elseif i == 4 then return t, p, v end
		return v, p, q
	end

	function K.collect(ctx, yield)
		local comps = ctx.comps
		local Y = comps[1]
		local nc = #comps
		local isRGB = nc == 3 and (ctx.adobe == 0 or (comps[1].id == 82 and comps[2].id == 71 and comps[3].id == 66))
		local prec = ctx.prec or 8
		local lvl = P2[prec - 1]
		local scale = 255 / (P2[prec] - 1) / 255
		local CB, CR = comps[2], comps[3]
		local step = 1
		local mcus = ctx.mcuX * ctx.mcuY
		if mcus > MAX_MCUS then step = ceil(sqrt(mcus / MAX_MCUS)) end

		local A = { n = 0, r = 0, g = 0, b = 0, W = {}, R = {}, G = {}, B = {}, wsum = 0 }
		for i = 1, BINS do A.W[i], A.R[i], A.G[i], A.B[i] = 0, 0, 0, 0 end
		local W, R, G, B = A.W, A.R, A.G, A.B
		local qy = Y.q0 / 8
		local qb = CB and CB.q0 / 8 or 0
		local qr = CR and CR.q0 / 8 or 0
		local ydcs = Y.dcs
		local cnt = 0
		for by = 0, Y.bhN - 1, step do
			for bx = 0, Y.bwN - 1, step do
				local yv = (ydcs[by * Y.bw + bx + 1] or 0) * qy + lvl
				local r, g, b
				if nc == 1 then
					r = yv * scale
					g, b = r, r
				else
					local i2 = floor(by * CB.v / Y.v) * CB.bw + floor(bx * CB.h / Y.h) + 1
					local i3 = floor(by * CR.v / Y.v) * CR.bw + floor(bx * CR.h / Y.h) + 1
					local v2 = (CB.dcs[i2] or 0) * qb
					local v3 = (CR.dcs[i3] or 0) * qr
					if isRGB then
						r, g, b = yv * scale, (v2 + lvl) * scale, (v3 + lvl) * scale
					else
						r = (yv + 1.402 * v3) * scale
						g = (yv - 0.344136 * v2 - 0.714136 * v3) * scale
						b = (yv + 1.772 * v2) * scale
					end
				end
				r = r < 0 and 0 or (r > 1 and 1 or r)
				g = g < 0 and 0 or (g > 1 and 1 or g)
				b = b < 0 and 0 or (b > 1 and 1 or b)
				A.n += 1
				A.r += r
				A.g += g
				A.b += b
				local h, s, v = K.hsv(r, g, b)
				if s > 0.08 and v > 0.06 then
					local l = (v + v * (1 - s)) / 2
					local mid = 1 - abs(2 * l - 1)
					local w = s * s * mid
					local bin = floor(h * BINS) % BINS + 1
					W[bin] += w
					R[bin] += w * r
					G[bin] += w * g
					B[bin] += w * b
					A.wsum += w
				end
				cnt += 1
				if cnt % 64 == 0 then yield() end
			end
		end
		return A
	end

	function K.finish(A)
		if A.n == 0 then return nil end
		local ar, ag, ab = A.r / A.n, A.g / A.n, A.b / A.n
		local W = A.W
		local best, bestScore = 1, -1
		for i = 1, BINS do
			local sc = W[i] + 0.5 * (W[(i - 2) % BINS + 1] + W[i % BINS + 1])
			if sc > bestScore then best, bestScore = i, sc end
		end
		local cr, cg, cb
		if A.wsum / A.n < 0.004 then
			cr, cg, cb = ar, ag, ab
		else
			local tw, tr, tg, tb = 0, 0, 0, 0
			for d = -1, 1 do
				local j = (best - 1 + d) % BINS + 1
				local f = d == 0 and 1 or 0.5
				tw += f * W[j]
				tr += f * A.R[j]
				tg += f * A.G[j]
				tb += f * A.B[j]
			end
			cr, cg, cb = tr / tw, tg / tw, tb / tw
		end
		local t = min(1, max(0, (A.wsum / A.n - 0.004) / 0.036))
		local h, s, v = K.hsv(cr, cg, cb)
		s *= 0.35 + 0.65 * t
		if s >= 0.2 then s = min(0.9, s + (1 - s) * 0.2 * t) end
		v = 0.75 + 0.2 * v
		local xr, xg, xb = K.rgb(h, s, v)
		local lum = 0.299 * ar + 0.587 * ag + 0.114 * ab
		return {
			accent = Color3.new(xr, xg, xb),
			average = Color3.new(ar, ag, ab),
			dark = lum < 0.35,
		}
	end

	function U.compute(bytes, yield)
		local data, rd, len = U.wrap(bytes)
		if len >= 8 and rd(data, 0) == 0x89 and rd(data, 1) == 0x50 then return nil end
		local ok, ctx = pcall(J.decode, data, rd, len, yield)
		if not ok or not ctx then return nil end
		local ok2, A = pcall(K.collect, ctx, yield)
		if not ok2 or not A then return nil end
		return K.finish(A)
	end

	function U.run(path)
		local okR, bytes = U.call(readfile, path)
		if not okR or type(bytes) ~= "string" or #bytes < 4 then return nil end
		local key = path .. "#" .. #bytes
		local hit = St.mem[key]
		if hit then return hit end
		local disk = U.loadDisk()
		local res = U.unpack(disk[key])
		if res then
			St.mem[key] = res
			return res
		end
		res = U.compute(bytes, U.yielder())
		if res then
			St.mem[key] = res
			disk[key] = U.pack(res)
			U.saveDisk()
		end
		return res
	end

	_G._nv_coverColor = function(path, onDone)
		local p = U.normPath(path)
		local function finish(res)
			if type(onDone) == "function" then
				local ok, err = pcall(onDone, res)
				if not ok then warn("Yunk coverColor callback: " .. tostring(err)) end
			end
		end
		if not p then
			task.spawn(finish, nil)
			return
		end
		local q = St.pending[p]
		if q then
			q[#q + 1] = finish
			return
		end
		q = { finish }
		St.pending[p] = q
		task.spawn(function()
			local ok, res = pcall(U.run, p)
			if not ok then res = nil end
			St.pending[p] = nil
			for i = 1, #q do q[i](res) end
		end)
	end
end
