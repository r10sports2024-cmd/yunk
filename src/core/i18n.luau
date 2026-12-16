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
		-- commands deck
		["Loading your commands"] = "Carregando seus comandos",
		["Commands are loading"] = "Carregando comandos",
		["Commands you run show up here"] = "Os comandos que você executa aparecem aqui",
		["Nothing yet"] = "Nada ainda",
		["Nothing matches that"] = "Nada corresponde a isso",
		["Type a command"] = "Digite um comando",
		["Run a command"] = "Executar um comando",
		["Quick toggles"] = "Atalhos rápidos",
		["Toggles"] = "Interruptores",
		["Recent"] = "Recentes",
		["Favorites"] = "Favoritos",
		["Custom"] = "Personalizado",
		["Fly around freely"] = "Voe livremente",
		["Walk through walls"] = "Atravesse paredes",
		["See everyone through walls"] = "Veja todos através das paredes",
		["Float"] = "Flutuar",
		["Hover where you stand"] = "Fique flutuando onde está",
		["Infinite jump"] = "Pulo infinito",
		["Jump again in mid air"] = "Pule novamente no ar",
		["Jump"] = "Pulo",
		["Try again"] = "Tentar novamente",
		-- music deck
		["Loading your music"] = "Carregando sua música",
		["Getting your music ready"] = "Preparando sua música",
		["Getting the player ready"] = "Preparando o player",
		["Loading songs"] = "Carregando músicas",
		["Loading your Liked Songs"] = "Carregando suas músicas curtidas",
		["Loading your playlists"] = "Carregando suas playlists",
		["No songs yet"] = "Nenhuma música ainda",
		["Search SoundCloud in Library to add some"] = "Busque no SoundCloud",
		["Search songs or SoundCloud"] = "Pesquise músicas ou SoundCloud",
		["Search SoundCloud"] = "Pesquisar no SoundCloud",
		["Search Spotify"] = "Pesquisar no Spotify",
		["Searching SoundCloud"] = "Pesquisando no SoundCloud",
		["Searching Spotify"] = "Pesquisando no Spotify",
		["SoundCloud results"] = "Resultados do SoundCloud",
		["Spotify results"] = "Resultados do Spotify",
		["No results on SoundCloud"] = "Nenhum resultado no SoundCloud",
		["Nothing found on Spotify."] = "Nada encontrado no Spotify.",
		["Up next"] = "A seguir",
		["Library"] = "Biblioteca",
		["Playlists"] = "Playlists",
		["Lyrics"] = "Letras",
		["Playlist"] = "Playlist",
		["Playlist name"] = "Nome da playlist",
		["New playlist name"] = "Nome da nova playlist",
		["Rename"] = "Renomear",
		["No playlists yet."] = "Nenhuma playlist ainda.",
		["No playlists yet. Name one above and press Enter to create it."] = "Nenhuma playlist ainda. Dê um nome acima e pressione Enter para criar.",
		["Nothing else is queued. Pick something from Library."] = "Nada mais na fila. Escolha algo na Biblioteca.",
		["Liked Songs"] = "Músicas curtidas",
		["No liked songs yet."] = "Nenhuma música curtida ainda.",
		["Recently played"] = "Tocadas recentemente",
		["Your library is empty."] = "Sua biblioteca está vazia.",
		["This playlist is empty."] = "Esta playlist está vazia.",
		["Hold to delete"] = "Segure para excluir",
		["Hold a playlist to delete it"] = "Segure uma playlist para excluí-la",
		["Finding lyrics"] = "Procurando letras",
		["Lyrics are not available right now."] = "Letras não disponíveis agora.",
		["No lyrics found for this song."] = "Nenhuma letra encontrada para esta música.",
		["This song is instrumental."] = "Esta música é instrumental.",
		["Play a song to see its lyrics here."] = "Toque uma música para ver a letra aqui.",
		["Press play to start your library"] = "Aperte play para iniciar sua biblioteca",
		["Every song is already in this playlist."] = "Todas as músicas já estão nesta playlist.",
		["This playlist has no songs in your library yet"] = "Esta playlist ainda não tem músicas da sua biblioteca",
		["Saving to your library"] = "Salvando na sua biblioteca",
		["Deleted"] = "Excluída",
		["Albums"] = "Álbuns",
		["Songs"] = "Músicas",
		["Apple Music is linked"] = "Apple Music conectado",
		["Apple Music is paused"] = "Apple Music pausado",
		["Apple Music is closed"] = "Apple Music fechado",
		["Playing from Apple Music"] = "Tocando pelo Apple Music",
		["Playing from Spotify"] = "Tocando pelo Spotify",
		["Your Spotify library"] = "Sua biblioteca do Spotify",
		["Up next on Spotify"] = "A seguir no Spotify",
		["Spotify has nothing queued right now."] = "O Spotify não tem nada na fila agora.",
		["Play something in Apple Music to see it here"] = "Toque algo no Apple Music para ver aqui",
		["Play something in Spotify to see it here"] = "Toque algo no Spotify para ver aqui",
		-- players deck
		["Search players"] = "Pesquisar jogadores",
		["Filter"] = "Filtrar",
		["Team"] = "Time",
		["Everyone"] = "Todos",
		["Nearby"] = "Próximos",
		["Friends here"] = "Amigos aqui",
		["No friends in this server"] = "Nenhum amigo neste servidor",
		["New account"] = "Conta nova",
		["Selected"] = "Selecionado",
		["Spectate"] = "Espectar",
		["Copy name"] = "Copiar nome",
		["Go to"] = "Ir até",
		["Clipboard is not available"] = "Área de transferência indisponível",
		["Distance unknown"] = "Distância desconhecida",
		-- scripts deck
		["Discover something for your game"] = "Descubra algo para o seu jogo",
		["Search scripts or games"] = "Pesquisar scripts ou jogos",
		["Trending"] = "Em alta",
		["Keyless"] = "Sem key",
		["Suggested"] = "Sugeridos",
		["No scripts found"] = "Nenhum script encontrado",
		["Couldn't load scripts"] = "Não foi possível carregar os scripts",
		["Try again, or switch the source at the top right."] = "Tente novamente ou troque a fonte no canto superior direito.",
		["Nothing selected"] = "Nada selecionado",
		["No description yet."] = "Sem descrição ainda.",
		["No stats yet"] = "Sem estatísticas ainda",
		["Unknown author"] = "Autor desconhecido",
		["Untitled"] = "Sem título",
		["Verified"] = "Verificado",
		["Patched"] = "Corrigido",
		["Views"] = "Visualizações",
		["Likes"] = "Curtidas",
		["Runs"] = "Execuções",
		["Run"] = "Executar",
		["Key system"] = "Sistema de key",
		["Key link"] = "Link da key",
		["Link"] = "Link",
		["Script"] = "Script",
		["Search unavailable"] = "Pesquisa indisponível",
		["No suggested scripts here yet"] = "Nenhum script sugerido aqui ainda",
		["Recent uploads"] = "Envios recentes",
		["This script has no source to run."] = "Este script não tem código para executar.",
		["Couldn't save this script."] = "Não foi possível salvar este script.",
		["Saving isn't available here."] = "Salvar não está disponível aqui.",
		["Your executor can't copy to the clipboard."] = "Seu executor não pode copiar para a área de transferência.",
		["Your executor does not provide an HTTP request function."] = "Seu executor não fornece função de requisição HTTP.",
		["About"] = "Sobre",
		["Tags"] = "Tags",
		["Scope"] = "Escopo",
		["Body"] = "Corpo",
		["Page"] = "Página",
		["Loading"] = "Carregando",
		["Discord invite"] = "Convite do Discord",
		["Saves"] = "Salvamentos",
		-- settings deck
		["Make Yunk feel like yours"] = "Deixe o Yunk com a sua cara",
		["Categories"] = "Categorias",
		["Search settings"] = "Pesquisar configurações",
		["Commands, keybinds, alerts, performance and sound"] = "Comandos, atalhos, alertas, desempenho e som",
		["Quick settings"] = "Ajustes rápidos",
		["Shortcuts"] = "Atalhos",
		["Unlock FPS"] = "Liberar FPS",
		["Nametags"] = "Nametags",
		["Anti-spam"] = "Anti-spam",
		["Anti-spam bot"] = "Bot anti-spam",
		["Prefix"] = "Prefixo",
		["Starts a chat command"] = "Inicia um comando no chat",
		["Toggle interface"] = "Alternar interface",
		["Open or close Yunk"] = "Abrir ou fechar o Yunk",
		["Command bar"] = "Barra de comandos",
		["Open the command bar"] = "Abrir a barra de comandos",
		["Open panel on run"] = "Abrir painel ao executar",
		["Commands open their panel, or show a settings button when off"] = "Comandos abrem seu painel, ou mostram um botão de ajustes quando desligados",
		["Behavior"] = "Comportamento",
		["Behaviour"] = "Comportamento",
		["AI Agent"] = "Agente de IA",
		["Identity"] = "Identidade",
		["Logging"] = "Registro",
		["Tools"] = "Ferramentas",
		["Configs"] = "Perfis",
		["Performance"] = "Desempenho",
		["Roblox UI"] = "Interface da Roblox",
		["Alerts"] = "Alertas",
		["Chat protection"] = "Proteção do chat",
		["Keybinds"] = "Atalhos",
		["Provider"] = "Provedor",
		["Spotify"] = "Spotify",
		["Wallpaper"] = "Papel de parede",
		["Layouts"] = "Layouts",
		["Local identity"] = "Identidade local",
		["Privacy"] = "Privacidade",
		["Saved configs"] = "Perfis salvos",
		["Saved layouts"] = "Layouts salvos",
		["Sound"] = "Som",
		["Tabs"] = "Abas",
		["Transparency"] = "Transparência",
		["Username"] = "Nome de usuário",
		["Windows"] = "Janelas",
		["Chat log"] = "Registro do chat",
		["Display name"] = "Nome de exibição",
		["Frame rate"] = "Taxa de quadros",
		["From files"] = "Dos arquivos",
		["Hide nametags"] = "Ocultar nametags",
		["Immersive music"] = "Música imersiva",
		["Imports"] = "Importações",
		["Interface"] = "Interface",
		["Join log"] = "Registro de entradas",
		["Paste a Discord webhook URL"] = "Cole a URL do webhook do Discord",
		["Permissions"] = "Permissões",
		["Press a key"] = "Pressione uma tecla",
		["Session"] = "Sessão",
		["Source"] = "Fonte",
		["Apply"] = "Aplicar",
		["Auto-collapse contents"] = "Recolher conteúdo automaticamente",
		["Auto-align cards"] = "Alinhar cartões automaticamente",
		["Auto-exec on teleport"] = "Auto-executar ao teleportar",
		["Back to how Yunk sets it"] = "Voltar ao padrão do Yunk",
		["Background"] = "Segundo plano",
		["Blur the game behind the Player and the open Island"] = "Desfoca o jogo atrás do Player e da Ilha aberta",
		["Cap FPS in background"] = "Limitar FPS em segundo plano",
		["Chat darkness"] = "Escuridão do chat",
		["Chat webhook"] = "Webhook do chat",
		["Closing a window tucks it into a tab at the screen edge"] = "Fechar uma janela a guarda numa aba na borda da tela",
		["Color top buttons"] = "Colorir botões superiores",
		["Copy"] = "Copiar",
		["Cover blur"] = "Desfoque da capa",
		["Darken Roblox's chat window and input bar"] = "Escurece o chat e a barra de digitação da Roblox",
		["Drag a box to choose where a pop-out opens"] = "Arraste uma caixa para escolher onde o pop-out abre",
		["Fade the backing behind Roblox's top bar buttons"] = "Esmaece o fundo atrás dos botões da barra superior da Roblox",
		["Fold the dashboard when the pointer leaves"] = "Recolhe o painel quando o cursor sai",
		["Full-bleed album art that spreads behind the controls"] = "Capa em tela cheia atrás dos controles",
		["Glass blur"] = "Desfoque do vidro",
		["Glide"] = "Deslizar",
		["Go past the 60 FPS limit"] = "Ultrapassar o limite de 60 FPS",
		["Greet me when Yunk loads"] = "Cumprimentar quando o Yunk carregar",
		["Adjust speed, jump and similar values from the Island"] = "Ajuste velocidade, pulo e valores parecidos pela Ilha",
		["A music player panel you can keep open"] = "Um painel de música que você pode deixar aberto",
		["Animate"] = "Animar",
		["API key"] = "Chave de API",
		["AI/ holds the scripts you wrote."] = "AI/ guarda os scripts que você escreveu.",
		["Avatar"] = "Avatar",
		["Blur"] = "Desfoque",
		["Custom address"] = "Endereço personalizado",
		["Default"] = "Padrão",
		["Enter"] = "Enter",
		["Failed"] = "Falhou",
		["Featured"] = "Destaques",
		["Not now"] = "Agora não",
		["Open and close"] = "Abrir e fechar",
		["Run"] = "Executar",
		["Saved"] = "Salvo",
		["Skip"] = "Pular",
		["What it does"] = "O que faz",
		-- plus deck
		["Choose a user"] = "Escolha um usuário",
		["Pick someone from the list"] = "Escolha alguém da lista",
		["Commands that work on other Yunk users"] = "Comandos que funcionam em outros usuários do Yunk",
		["Get Plus"] = "Obter Plus",
		["No Plus"] = "Sem Plus",
		["Plus only"] = "Só no Plus",
		["Yunk users"] = "Usuários do Yunk",
		["Search display name or @username"] = "Pesquise nome de exibição ou @usuário",
		["Nobody here yet"] = "Ninguém aqui ainda",
		["Other players running Yunk in this server show up here automatically."] = "Outros jogadores usando Yunk neste servidor aparecem aqui automaticamente.",
		["Pick a user"] = "Escolha um usuário",
		["Connecting"] = "Conectando",
		["Ready"] = "Pronto",
		["Plus active"] = "Plus ativo",
		["Connected through Yunk"] = "Conectado pelo Yunk",
		["Plus commands need Yunk Plus. Get it at yunk.pro/purchase"] = "Comandos Plus precisam do Yunk Plus. Obtenha em yunk.pro/purchase",
		["Sent"] = "Enviado",
		["Visit yunk.pro/purchase"] = "Visite yunk.pro/purchase",
		["Freeze"] = "Congelar",
		["Bring"] = "Trazer",
		["Fake Ban"] = "Ban falso",
		["Drunk"] = "Bêbado",
		["Flip"] = "Girar",
		["Spasm"] = "Espasmo",
		["Cooldown"] = "Recarga",
		-- home / general
		["Pick a song from your library"] = "Escolha uma música",
		["Run"] = "Executar",
		["Loaded"] = "Carregado",
		["Link copied"] = "Link copiado",
		["Copied to clipboard"] = "Copiado para a área de transferência",
		["Saved to your library"] = "Salvo na sua biblioteca",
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
		local cmdsReady = text:match("^(%d+) commands ready$")
		if cmdsReady then return cmdsReady .. " comandos prontos" end
		local songCount = text:match("^(%d+) songs? in your library$")
		if songCount then return songCount .. (songCount == "1" and " música na sua biblioteca" or " músicas na sua biblioteca") end
		local tryCmd = text:match("^Try (.+)$")
		if tryCmd then return "Tente " .. tryCmd end
		local ran = text:match("^Running (.+)$")
		if ran then return "Executando " .. ran end
		local plusCd = text:match("^Cooldown (.+)$")
		if plusCd then return "Recarga " .. plusCd end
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
