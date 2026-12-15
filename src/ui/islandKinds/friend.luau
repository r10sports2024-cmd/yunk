return function(Cards, env)
 local _nvL = env._nvL
 local F = {HOLD = 5}
 function F.show(p)
  if _G._nv_islandFriends == false or not _nvL.notifEnabled or _G._nvQuietNotify then return false end
  local ok, id, display, name = pcall(function() return p.UserId, p.DisplayName, p.Name end)
  if not ok or not id then return false end
  local h = Cards.open("friend", {
    key = tostring(id),
    hold = F.HOLD,
    view = {thumb = id, lead = "Friend", title = tostring(display or name or "Someone"), sub = "Joined your server"},
  })
  if not h.alive then return false end
  Cards.ping()
  return true
 end
 _G._nv_islandFriend = F.show
 Cards.onStop(function()
  if _G._nv_islandFriend == F.show then _G._nv_islandFriend = nil end
 end)
end
