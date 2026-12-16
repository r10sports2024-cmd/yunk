return function(env)
local _nvL = env._nvL
	local I = {}
	local lang = (_nvL and _nvL.language == "pt") and "pt" or "en"
	local tracked = setmetatable({}, { __mode = "k" })
	local applying = false

	local DICT = {
		-- navigation / main
		["Home"] = "Início",
		["Commands"] = "Comandos",
		["Players"] = "Jogadores",
		["Music"] = "Música",
		["Scripts"] = "Scripts",
		["Settings"] = "Configurações",
		["Plus"] = "Plus",
		["Widgets"] = "Widgets",
		["Tutorial"] = "Tutorial",
		["Language"] = "Idioma",
		["Reset layout"] = "Restaurar layout",
		["Already running in this session"] = "Já está rodando nesta sessão",
		["Loading resources.."] = "Carregando recursos..",
		["Loading..."] = "Carregando...",
		["Search"] = "Pesquisar",
		["Close"] = "Fechar",
		["Open"] = "Abrir",
		["Back"] = "Voltar",
		["Save"] = "Salvar",
		["Cancel"] = "Cancelar",
		["Apply"] = "Aplicar",
		["Reset"] = "Redefinir",
		["Copy"] = "Copiar",
		["Copied"] = "Copiado",
		["Done"] = "Pronto",
		["On"] = "Ligado",
		["Off"] = "Desligado",
		["Enabled"] = "Ativado",
		["Disabled"] = "Desativado",
		["General"] = "Geral",
		["Appearance"] = "Aparência",
		["Theme"] = "Tema",
		["Themes"] = "Temas",
		["Theme color"] = "Cor do tema",
		["Wallpaper"] = "Papel de parede",
		["Keybinds"] = "Atalhos",
		["About"] = "Sobre",
		["Profile"] = "Perfil",
		["Server"] = "Servidor",
		["Friends"] = "Amigos",
		["Account"] = "Conta",
		["Online"] = "Online",
		["Status"] = "Status",
		["Clock"] = "Relógio",
		["Executor"] = "Executor",
		["Game"] = "Jogo",
		["Quick"] = "Ações",
		-- home deck
		["Welcome back, "] = "Bem-vindo de volta, ",
		["It's sunrise, the day is just getting started"] = "O sol está nascendo, o dia está só começando",
		["It's the middle of the night, night owl"] = "É madrugada, coruja",
		["Good morning, have a good one"] = "Bom dia, tenha um ótimo dia",
		["It's midday, sun's at the top"] = "É meio-dia, o sol está no topo",
		["Good afternoon, hope it's going well"] = "Boa tarde, espero que esteja tudo bem",
		["It's golden hour"] = "É a hora dourada",
		["It's sunset, wind down a little"] = "É o pôr do sol, relaxe um pouco",
		["Good evening, the night is yours"] = "Boa noite, a noite é sua",
		["Quick Commands"] = "Comandos rápidos",
		["Quick actions"] = "Ações rápidas",
		["Cmds"] = "Comandos",
		["Discord"] = "Discord",
		["Bypasser"] = "Bypass de voz",
		["Chatedit"] = "Editar chat",
		["Now playing"] = "Tocando agora",
		["Nothing playing"] = "Nada tocando",
		["Pick a song from your library"] = "Escolha uma música da sua biblioteca",
		["Playing"] = "Tocando",
		["Paused"] = "Pausado",
		["This game"] = "Este jogo",
		["Copy link"] = "Copiar",
		["Job ID"] = "ID do job",
		["This server"] = "Este servidor",
		["Jogadores"] = "Jogadores",
		["Ping"] = "Ping",
		["Uptime"] = "Tempo online",
		["Rejoin"] = "Reentrar",
		["Server hop"] = "Trocar servidor",
		["Friends online"] = "Amigos online",
		["Looking for your friends"] = "Procurando seus amigos",
		["No friends online right now"] = "Nenhum amigo online agora",
		["None of them are in this game"] = "Nenhum deles está neste jogo",
		["Friends could not be loaded"] = "Não foi possível carregar os amigos",
		["Invite link copied"] = "Convite copiado",
		["Invite copied to clipboard."] = "Convite copiado para a área de transferência.",
		["Click to copy"] = "Clique para copiar",
		["Copied to clipboard!"] = "Copiado para a área de transferência!",
		["Show current framerate"] = "Mostrar taxa de quadros atual",
		["FPS"] = "FPS",
		["FPS Counter"] = "Contador de FPS",
		-- home tab / profile
		["Welcome, "] = "Bem-vindo, ",
		["Quick actions"] = "Ações rápidas",
		["Friends"] = "Amigos",
		["Account age"] = "Idade da conta",
		["Joined"] = "Entrou",
		["Online friends"] = "Amigos online",
		["Server info"] = "Info do servidor",
		["Game info"] = "Info do jogo",
		["Commands"] = "Comandos",
		["Scripts"] = "Scripts",
		["Music"] = "Música",
		["Settings"] = "Configurações",
		["Plus"] = "Plus",
		["Theme"] = "Tema",
		["Reload"] = "Recarregar",
		["Hide"] = "Ocultar",
		["Show"] = "Mostrar",
		-- common toggles / panels / notifications
		["Enabled"] = "Ativado",
		["Disabled"] = "Desativado",
		["Speed"] = "Velocidade",
		["Fly"] = "Voar",
		["Superfly"] = "Super voo",
		["Noclip"] = "Atravessar paredes",
		["Infinite Jump"] = "Pulo infinito",
		["Godmode"] = "Invulnerabilidade",
		["Teleport"] = "Teleporte",
		["Aimbot"] = "Aimbot",
		["ESP"] = "ESP",
		["Radar"] = "Radar",
		["Players"] = "Jogadores",
		["Player"] = "Jogador",
		["Target"] = "Alvo",
		["Server"] = "Servidor",
		["Server hop"] = "Trocar servidor",
		["Rejoin"] = "Reentrar",
		["Theme Scene"] = "Cena do tema",
		["Notifications"] = "Notificações",
		["Feature"] = "Recurso",
		["Features"] = "Recursos",
		["Effects"] = "Efeitos",
		["Visuals"] = "Visual",
		["Movement"] = "Movimento",
		["Character"] = "Personagem",
		["World"] = "Mundo",
		["Misc"] = "Diversos",
		["Fun"] = "Diversão",
		["Troll"] = "Troll",
		["Utility"] = "Utilidade",
		["Extras"] = "Extras",
		["Exploit"] = "Exploit",
		["Plugins"] = "Plugins",
		["Auto execute"] = "Executar automaticamente",
		["Auto Execute"] = "Executar automaticamente",
		["Binds"] = "Atalhos",
		["Pinned"] = "Fixados",
		["Recent"] = "Recentes",
		["All"] = "Todos",
		["None"] = "Nenhum",
		["Yes"] = "Sim",
		["No"] = "Não",
		["OK"] = "OK",
		["Volume"] = "Volume",
		["Play"] = "Tocar",
		["Pause"] = "Pausar",
		["Next"] = "Próxima",
		["Previous"] = "Anterior",
		["Shuffle"] = "Aleatório",
		["Repeat"] = "Repetir",
		["Queue"] = "Fila",
		["Lyrics"] = "Letras",
		["Now Playing"] = "Tocando agora",
		["Search music"] = "Pesquisar música",
		["Loading"] = "Carregando",
		["Error"] = "Erro",
		["Success"] = "Sucesso",
		["Warning"] = "Aviso",
		["Info"] = "Informação",
		["Confirm"] = "Confirmar",
		["Delete"] = "Excluir",
		["Remove"] = "Remover",
		["Add"] = "Adicionar",
		["New"] = "Novo",
		["Edit"] = "Editar",
		["Rename"] = "Renomear",
		["Export"] = "Exportar",
		["Import"] = "Importar",
		["Refresh"] = "Atualizar",
		["Changed"] = "Alterado",
		["Added"] = "Adicionado",
		["Fixed"] = "Corrigido",
		["Removed"] = "Removido",
		["Update"] = "Atualizar",
		["Updates"] = "Atualizações",
		["What's new"] = "Novidades",
		["Keep"] = "Manter",
		["Discard"] = "Descartar",
		["Restore"] = "Restaurar",
		["Keyboard"] = "Teclado",
		["Mouse"] = "Mouse",
		["Mobile"] = "Celular",
		["Language"] = "Idioma",
		["Portuguese"] = "Português",
		["English"] = "Inglês",
		["Português"] = "Português",
		["Inglês"] = "Inglês",
	}

	local MONTHS = {
		january = "janeiro", february = "fevereiro", march = "março", april = "abril",
		may = "maio", june = "junho", july = "julho", august = "agosto",
		september = "setembro", october = "outubro", november = "novembro", december = "dezembro",
	}
	local WEEKDAYS = { Mon = "Seg", Tue = "Ter", Wed = "Qua", Thu = "Qui", Fri = "Sex", Sat = "Sáb", Sun = "Dom" }

	local function translate(text)
		if type(text) ~= "string" or text == "" then return text end
		if lang ~= "pt" then return text end
		local hit = DICT[text]
		if hit then return hit end
		local name = text:match("^Welcome back, (.+)$")
		if name then return "Bem-vindo de volta, " .. name end
		local welcome = text:match("^Welcome, (.+)$")
		if welcome then return "Bem-vindo, " .. welcome end
		local place = text:match("^Place (%d+)$")
		if place then return "Lugar " .. place end
		local by = text:match("^By (.+)$")
		if by then return "Por " .. by end
		local month, year = text:match("^Joined Roblox in (%a+) (%d+)$")
		if month and year then return "Entrou no Roblox em " .. (MONTHS[month:lower()] or month) .. " de " .. year end
		local days = text:match("^Account (%d+) days? old$")
		if days then return "Conta com " .. days .. (days == "1" and " dia" or " dias") end
		local years = text:match("^Account (%d+) years? old$")
		if years then return "Conta com " .. years .. (years == "1" and " ano" or " anos") end
		local n1 = text:match("^(%d+) of them is playing this game$")
		if n1 then return n1 .. " deles está jogando este jogo" end
		local n2 = text:match("^(%d+) of them are playing this game$")
		if n2 then return n2 .. " deles estão jogando este jogo" end
		local num, suf = text:match("^(%d+)([dy])$")
		if num then return num .. (suf == "y" and "a" or "d") end
		local wd, day = text:match("^(%a%a%a) (%d+)$")
		if wd and WEEKDAYS[wd] then return WEEKDAYS[wd] .. " " .. day end
		local count, noun = text:match("^(%d+) (%a+)$")
		if count and DICT[noun] then return count .. " " .. DICT[noun] end
		return text
	end

	function I.t(text) return translate(text) end
	function I.has(text) return DICT[text] ~= nil end

	local function applyLabel(obj, source)
		local want = translate(source)
		if obj.Text == want then return end
		applying = true
		pcall(function() obj.Text = want end)
		applying = false
	end

	local function onChanged(obj)
		if applying then return end
		local ok, raw = pcall(function() return obj.Text end)
		if not ok or type(raw) ~= "string" then return end
		if raw == "" then return end
		local src = obj:GetAttribute("NvSrc")
		if type(src) == "string" then
			local want = translate(src)
			if raw == want then return end
		end
		pcall(function() obj:SetAttribute("NvSrc", raw) end)
		applyLabel(obj, raw)
	end

	function I.attach(obj)
		if typeof(obj) ~= "Instance" then return end
		local cls = obj.ClassName
		if cls ~= "TextLabel" and cls ~= "TextButton" and cls ~= "TextBox" then return end
		if tracked[obj] then return end
		tracked[obj] = true
		local ok, raw = pcall(function() return obj.Text end)
		if ok and type(raw) == "string" then
			pcall(function() obj:SetAttribute("NvSrc", raw) end)
			if lang == "pt" then applyLabel(obj, raw) end
		end
		pcall(function()
			obj:GetPropertyChangedSignal("Text"):Connect(function() onChanged(obj) end)
		end)
	end

	function I.setLang(newLang, silent)
		newLang = newLang == "pt" and "pt" or "en"
		lang = newLang
		if _nvL then _nvL.language = lang end
		for obj in tracked do
			if typeof(obj) == "Instance" and obj.Parent ~= nil then
				local src = obj:GetAttribute("NvSrc")
				if type(src) == "string" then
					local want = translate(src)
					if obj.Text ~= want then
						applying = true
						pcall(function() obj.Text = want end)
						applying = false
					end
				end
			end
		end
		if not silent and type(_G._nv_saveSettings) == "function" then pcall(_G._nv_saveSettings) end
		if type(I.onChange) == "function" then pcall(I.onChange, lang) end
	end

	function I.getLang() return lang end
	function I.toggle()
		I.setLang(lang == "pt" and "en" or "pt")
		return lang
	end
	function I.label() return lang == "pt" and "PT" or "EN" end

	_G._nv_i18n = I
end
