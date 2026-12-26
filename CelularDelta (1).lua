local player = game:GetService("Players").LocalPlayer
local destino = (gethui and gethui()) or player:WaitForChild("PlayerGui")
local antigo = destino:FindFirstChild("MeuCelular")
if antigo then antigo:Destroy() end

local function criar(classe, pai, props)
	local o = Instance.new(classe)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = pai
	return o
end
local function redondo(o, r)
	criar("UICorner", o, {CornerRadius = UDim.new(r or 0.25, 0)})
	return o
end

local branco, preto = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local cinza, verde = Color3.fromRGB(60, 60, 64), Color3.fromRGB(52, 199, 89)
local azul, laranja = Color3.fromRGB(10, 132, 255), Color3.fromRGB(255, 159, 10)

local gui = criar("ScreenGui", destino, {Name = "MeuCelular", ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling})

local Estado = game:GetService("HttpService")
local estado, leitores = {}, {}
pcall(function()
	if isfile("celular_estado.txt") then estado = Estado:JSONDecode(readfile("celular_estado.txt")) end
end)
local function lembrar(chave, ler, por)
	leitores[chave] = ler
	if estado[chave] ~= nil then pcall(por, estado[chave]) end
end
task.spawn(function()
	local ultimo
	while gui.Parent do
		task.wait(3)
		pcall(function()
			for chave, ler in pairs(leitores) do estado[chave] = ler() end
			local novo = Estado:JSONEncode(estado)
			if novo ~= ultimo then
				writefile("celular_estado.txt", novo)
				ultimo = novo
			end
		end)
	end
end)

local function texto(pai, t, x, y, w, h)
	return criar("TextLabel", pai, {Text = t, TextScaled = true, TextColor3 = branco,
		Font = Enum.Font.GothamMedium, BackgroundTransparency = 1,
		Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h)})
end
local clique = criar("Sound", gui, {SoundId = "rbxasset://sounds/electronicpingshort.wav",
	Volume = 0.3, PlaybackSpeed = 2})
local sonsLigados = true
local acoes = {}
local function botao(pai, t, x, y, w, h, cor, acao)
	local b = redondo(criar("TextButton", pai, {Text = t, TextScaled = true, TextColor3 = branco,
		Font = Enum.Font.GothamBold, BackgroundColor3 = cor or cinza,
		Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h)}))
	-- efeito 3D: claro em cima, escuro embaixo
	criar("UIGradient", b, {Rotation = 90, Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, branco),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(205, 205, 205)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 110, 110))})})
	b.Activated:Connect(function() if sonsLigados then clique:Play() end end)
	if acao then b.Activated:Connect(acao) acoes[b] = acao end
	return b
end
local function campo(pai, dica, x, y, w, h)
	return redondo(criar("TextBox", pai, {PlaceholderText = dica, Text = "", ClearTextOnFocus = false,
		TextScaled = true, BackgroundColor3 = branco, TextColor3 = preto,
		Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h)}), 0.15)
end

local abrir = botao(gui, "📱", 0, 0, 0, 0, cinza)
abrir.Size, abrir.Position = UDim2.fromOffset(55, 55), UDim2.new(0, 10, 0.5, 0)

-- Corpo do iPhone
local corpo = redondo(criar("Frame", gui, {Visible = false, BackgroundColor3 = preto,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.5, 0.92)}), 0.13)
criar("UIAspectRatioConstraint", corpo, {AspectRatio = 0.49})
local borda = criar("UIStroke", corpo, {Thickness = 6, Color = branco})
criar("UIGradient", borda, {Rotation = 35, Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(235, 235, 240)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(80, 80, 90)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 200, 210))})})
local visor = redondo(criar("Frame", corpo, {BackgroundColor3 = Color3.fromRGB(28, 30, 70),
	Position = UDim2.fromScale(0.035, 0.018), Size = UDim2.fromScale(0.93, 0.964)}), 0.11)
redondo(criar("Frame", visor, {BackgroundColor3 = preto, Position = UDim2.fromScale(0.34, 0.012),
	Size = UDim2.fromScale(0.32, 0.038)}), 0.5)
do
	local lado = redondo(criar("Frame", gui, {Visible = false, ZIndex = 0, AnchorPoint = corpo.AnchorPoint,
		BackgroundColor3 = Color3.fromRGB(85, 85, 95), Position = UDim2.new(0.5, 9, 0.5, 7), Size = corpo.Size}), 0.13)
	criar("UIAspectRatioConstraint", lado, {AspectRatio = 0.49})
	criar("UIStroke", lado, {Thickness = 6, Color = Color3.fromRGB(45, 45, 52)})
	corpo:GetPropertyChangedSignal("Visible"):Connect(function() lado.Visible = corpo.Visible end)
	corpo:GetPropertyChangedSignal("Position"):Connect(function()
		lado.Position = corpo.Position + UDim2.fromOffset(9, 7)
	end)
end
local hora = texto(visor, "", 0.06, 0.015, 0.22, 0.032)

local telas, rodada = {}, 0
local som = criar("Sound", gui, {Looped = true, Volume = 1})
local function mostrar(nome)
	rodada += 1 -- encerra jogos e animações
	for n, t in pairs(telas) do t.Visible = (n == nome) end
end
local function tela(nome)
	telas[nome] = criar("Frame", visor, {Visible = false, BackgroundTransparency = 1,
		Position = UDim2.fromScale(0, 0.07), Size = UDim2.fromScale(1, 0.86)})
	return telas[nome]
end
local inicio = tela("inicio")
local posicao = 0
local function app(nome, icone, cor)
	local x = 0.07 + (posicao % 3) * 0.31
	local y = 0.04 + math.floor(posicao / 3) * 0.19
	posicao += 1
	local t = tela(nome)
	botao(inicio, icone, x, y, 0.24, 0.12, cor, function() mostrar(nome) end)
	texto(inicio, nome, x - 0.02, y + 0.125, 0.28, 0.03)
	texto(t, nome, 0.1, 0, 0.8, 0.07)
	return t
end

-- Música (continua tocando fora do app)
local musica = app("Música", "🎵", Color3.fromRGB(250, 45, 85))
local caixa = campo(musica, "ID da música", 0.1, 0.09, 0.8, 0.09)
local function tocarId(id)
	som:Stop()
	if som.Volume <= 0 then som.Volume = 1 end
	som.SoundId = "rbxassetid://" .. id
	som:Play()
end
botao(musica, "▶ Tocar", 0.1, 0.2, 0.8, 0.09, verde, function()
	local id = caixa.Text:match("%d+")
	if id then tocarId(id) end
end)
botao(musica, "⏹ Parar", 0.1, 0.31, 0.8, 0.09, cinza, function() som:Stop() end)

-- Músicas salvas (arquivo guardado pelo Delta no seu aparelho)
local ARQUIVO = "celular_musicas.txt"
local salvas = {}
pcall(function()
	if isfile(ARQUIVO) then
		for linha in readfile(ARQUIVO):gmatch("[^\r\n]+") do
			local id, nome = linha:match("^(%d+)|?(.*)$")
			if id then table.insert(salvas, {id = id, nome = nome}) end
		end
	end
end)
local nomeMusica = campo(musica, "Nome da música", 0.1, 0.42, 0.8, 0.09)
local paginaSalvas = tela("salvas")
texto(paginaSalvas, "Minhas músicas", 0.1, 0, 0.8, 0.07)
botao(paginaSalvas, "‹ Voltar", 0.25, 0.9, 0.5, 0.08, azul, function() mostrar("Música") end)
botao(musica, "📂 Minhas músicas", 0.1, 0.71, 0.8, 0.09, azul, function() mostrar("salvas") end)
local listaSalvas = criar("ScrollingFrame", paginaSalvas, {BackgroundTransparency = 1, BorderSizePixel = 0,
	Position = UDim2.fromScale(0.08, 0.1), Size = UDim2.fromScale(0.84, 0.77),
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4})
criar("UIListLayout", listaSalvas, {Padding = UDim.new(0, 4)})
local aviso_m = texto(musica, "", 0.1, 0.83, 0.8, 0.05)

local function gravar()
	local linhas = {}
	for _, m in ipairs(salvas) do table.insert(linhas, m.id .. "|" .. m.nome) end
	local ok = pcall(writefile, ARQUIVO, table.concat(linhas, "\n"))
	aviso_m.Text = ok and "Salvo!" or "Não deu para salvar"
end
local function atualizar()
	for _, c in ipairs(listaSalvas:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	for i, m in ipairs(salvas) do
		local linha = criar("Frame", listaSalvas, {BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, 44)})
		botao(linha, "▶ " .. (m.nome ~= "" and m.nome or m.id), 0, 0, 0.78, 1, cinza, function()
			caixa.Text = m.id
			tocarId(m.id)
		end)
		botao(linha, "✕", 0.81, 0, 0.19, 1, Color3.fromRGB(190, 50, 50), function()
			table.remove(salvas, i)
			gravar()
			aviso_m.Text = "Removida"
			atualizar()
		end)
	end
end
botao(musica, "💾 Salvar", 0.1, 0.53, 0.8, 0.09, laranja, function()
	local id = caixa.Text:match("%d+")
	if not id then aviso_m.Text = "Digite um ID" return end
	for _, m in ipairs(salvas) do
		if m.id == id then aviso_m.Text = "Já está salva" return end
	end
	local nome = nomeMusica.Text:gsub("[\r\n|]", " ")
	table.insert(salvas, {id = id, nome = nome})
	nomeMusica.Text = ""
	gravar()
	atualizar()
end)
atualizar()

local repetir
repetir = botao(musica, "🔁 Repetir: ligado", 0.1, 0.62, 0.8, 0.08, cinza, function()
	som.Looped = not som.Looped
	repetir.Text = som.Looped and "🔁 Repetir: ligado" or "🔁 Repetir: desligado"
end)

lembrar("musica", function()
	return {id = caixa.Text, repete = som.Looped, tocando = som.IsPlaying and som.SoundId:match("%d+") or ""}
end, function(v)
	caixa.Text, som.Looped = v.id, v.repete
	if v.tocando and v.tocando ~= "" then
		som.SoundId = "rbxassetid://" .. v.tocando
		som:Play()
	end
end)

-- quem abriu a pesquisa: nil = app Música; função = um jogo
local retorno = {}

-- Pesquisa de músicas da biblioteca do Roblox
do
local pagina = tela("pesquisa")
texto(pagina, "Pesquisar música", 0.1, 0, 0.8, 0.07)
local termo = campo(pagina, "Nome ou estilo", 0.06, 0.09, 0.66, 0.08)
local situacao = texto(pagina, "", 0.06, 0.33, 0.88, 0.05)
local lista = criar("ScrollingFrame", pagina, {BackgroundTransparency = 1, BorderSizePixel = 0,
	Position = UDim2.fromScale(0.06, 0.39), Size = UDim2.fromScale(0.88, 0.49),
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4})
criar("UIListLayout", lista, {Padding = UDim.new(0, 4)})
local pedido, paginas, carregando = 0, nil, false
local function acrescentar(itens)
	for _, m in ipairs(itens) do
		local b = botao(lista, m.Title, 0, 0, 1, 0, cinza, function()
			caixa.Text = tostring(m.Id)
			nomeMusica.Text = m.Title
			if retorno.escolher then
				retorno.escolher(m.Id) -- volta direto para o jogo
				return
			end
			tocarId(m.Id)
			situacao.Text = "Volte para salvar ou parar"
		end)
		b.Size = UDim2.new(1, -8, 0, 36)
	end
end
lista:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
	if carregando or not paginas or paginas.IsFinished then return end
	if lista.CanvasPosition.Y + lista.AbsoluteWindowSize.Y < lista.AbsoluteCanvasSize.Y - 60 then return end
	carregando = true
	local meu, p = pedido, paginas
	local ok = pcall(function() p:AdvanceToNextPageAsync() end)
	if ok and meu == pedido then acrescentar(p:GetCurrentPage()) end
	task.wait(1)
	carregando = false
end)
local function buscar(palavra)
	if palavra == "" then return end
	pedido += 1
	local meu = pedido
	situacao.Text = "Pesquisando..."
	paginas = nil
	for _, c in ipairs(lista:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	lista.CanvasPosition = Vector2.zero
	local ok, res = pcall(function()
		local params = Instance.new("AudioSearchParams")
		params.SearchKeyword = palavra
		return game:GetService("AssetService"):SearchAudioAsync(params)
	end)
	if meu ~= pedido then return end
	if not ok then
		warn(res)
		situacao.Text = "A pesquisa não funcionou aqui"
		return
	end
	paginas = res
	local itens = res:GetCurrentPage()
	situacao.Text = #itens > 0 and (#itens .. " músicas, role para ver mais") or "Nada encontrado"
	acrescentar(itens)
end
botao(pagina, "🔍", 0.75, 0.09, 0.19, 0.08, verde, function() buscar(termo.Text) end)
for i, estilo in ipairs({{"Funk", "funk"}, {"Forró", "forro"}, {"Sertanejo", "sertanejo"},
	{"Phonk", "phonk"}, {"Trap", "trap"}, {"Pop", "pop"}}) do
	local x, y = 0.06 + ((i - 1) % 3) * 0.3, 0.19 + math.floor((i - 1) / 3) * 0.07
	botao(pagina, estilo[1], x, y, 0.28, 0.06, azul, function()
		termo.Text = estilo[2]
		buscar(estilo[2])
	end)
end
botao(pagina, "‹ Voltar", 0.25, 0.9, 0.5, 0.08, azul, function() mostrar(retorno.escolher and "Magic Tiles" or "Música") end)
botao(musica, "🔍 Pesquisar", 0.1, 0.9, 0.8, 0.08, verde, function() retorno.escolher = nil mostrar("pesquisa") end)
end

-- Calculadora
local calc = app("Calculadora", "🧮", laranja)
local visorCalc = texto(calc, "0", 0.08, 0.1, 0.84, 0.13)
local atual, guardado, op, pronto = "", nil, nil, false
local function resolver()
	local a, b = guardado, tonumber(atual)
	if not (a and b and op) then return end
	local r
	if op == "+" then r = a + b elseif op == "-" then r = a - b
	elseif op == "×" then r = a * b elseif b ~= 0 then r = a / b end
	atual, guardado, op = r and tostring(r) or "", nil, nil
	visorCalc.Text = r and atual or "Erro"
end
for i, t in ipairs({"AC","⌫","%","÷","7","8","9","×","4","5","6","-","1","2","3","+","±","0",".","="}) do
	local x, y = 0.06 + ((i - 1) % 4) * 0.23, 0.26 + math.floor((i - 1) / 4) * 0.13
	botao(calc, t, x, y, 0.19, 0.11, (i % 4 == 0) and laranja or cinza, function()
		if tonumber(t) then
			if pronto then atual, pronto = "", false end
			atual ..= t
		elseif t == "." then
			if pronto then atual, pronto = "", false end
			if not atual:find(".", 1, true) then atual = (atual == "" and "0" or atual) .. "." end
		elseif t == "AC" then
			atual, guardado, op, pronto = "", nil, nil, false
		elseif t == "⌫" then
			atual, pronto = atual:sub(1, -2), false
		elseif t == "%" or t == "±" then
			local n = tonumber(atual)
			if n then atual = tostring(t == "%" and n / 100 or -n) end
		elseif t == "=" then
			resolver()
			pronto = true
			visorCalc.Text = atual ~= "" and atual or visorCalc.Text
			return
		else
			resolver()
			if atual ~= "" then guardado, atual = tonumber(atual), "" end
			if guardado then op = t end
			pronto = false
		end
		if op then
			visorCalc.Text = guardado .. " " .. op .. " " .. atual
		else
			visorCalc.Text = atual ~= "" and atual or "0"
		end
	end)
end

lembrar("calc", function()
	return {atual = atual, guardado = guardado, op = op, pronto = pronto, tela = visorCalc.Text}
end, function(v)
	atual, guardado, op, pronto, visorCalc.Text = v.atual, v.guardado, v.op, v.pronto, v.tela
end)

-- Notas (ficam salvas enquanto o celular existir)
local notas = app("Notas", "📝", Color3.fromRGB(200, 160, 0))
local bloco = campo(notas, "Escreva aqui...", 0.06, 0.1, 0.88, 0.82)
bloco.MultiLine, bloco.TextWrapped, bloco.TextScaled, bloco.TextSize = true, true, false, 16
bloco.TextXAlignment, bloco.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top

bloco:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 8) -- borda menor
criar("UIPadding", bloco, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
	PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)})

-- Pasta de jogos
local pasta = app("Jogos", "🎮", Color3.fromRGB(90, 90, 200))
local nJogo = 0
local function jogo(nome, icone, cor)
	local x, y = 0.07 + (nJogo % 3) * 0.31, 0.1 + math.floor(nJogo / 3) * 0.19
	nJogo += 1
	local t = tela(nome)
	botao(pasta, icone, x, y, 0.24, 0.12, cor, function() mostrar(nome) end)
	texto(pasta, nome, x - 0.02, y + 0.125, 0.28, 0.03)
	texto(t, nome, 0.15, 0, 0.7, 0.07)
	botao(t, "‹", 0.03, 0, 0.12, 0.07, cinza, function() mostrar("Jogos") end)
	return t
end

-- Jogo 1: tocar no alvo
local alvo = jogo("Alvo", "🎯", verde)
local placar = texto(alvo, "", 0.1, 0.09, 0.8, 0.06)
local pontos, fim = 0, 0
local bola
bola = botao(alvo, "🎯", 0.4, 0.5, 0.2, 0.11, azul, function()
	if os.clock() > fim then return end
	pontos += 1
	placar.Text = "Pontos: " .. pontos
	bola.Position = UDim2.fromScale(math.random(5, 75) / 100, math.random(28, 85) / 100)
end)
local dificuldade, bDif = 1, nil
bDif = botao(alvo, "Fácil", 0.05, 0.17, 0.4, 0.08, azul, function()
	dificuldade = dificuldade % 3 + 1
	bDif.Text = ({"Fácil", "Médio", "Difícil"})[dificuldade]
end)
botao(alvo, "Começar (20 s)", 0.5, 0.17, 0.45, 0.08, verde, function()
	local minha = rodada + 0
	task.spawn(function()
		local x, y, vx, vy = 0.4, 0.5, 0.25, 0.18
		task.wait()
		local este = fim
		while este == fim and minha == rodada and os.clock() < fim do
			local dt = math.min(task.wait(), 0.05) * dificuldade
			if pontos >= 10 then -- depois de 10 pontos o alvo anda
				x, y = x + vx * dt, y + vy * dt
				if x < 0.02 or x > 0.78 then vx = -vx x = math.clamp(x, 0.02, 0.78) end
				if y < 0.28 or y > 0.87 then vy = -vy y = math.clamp(y, 0.28, 0.87) end
				bola.Position = UDim2.fromScale(x, y)
			end
		end
	end)
	pontos, fim = 0, os.clock() + 20
	placar.Text = "Pontos: 0"
	local meu = fim
	task.delay(20, function()
		if meu == fim then placar.Text = "Fim! Pontos: " .. pontos end
	end)
end)

lembrar("alvo", function() return placar.Text end, function(v) placar.Text = v end)

-- Jogo 2: jogo da velha para 2 pessoas
local velha = jogo("Velha", "❌", azul)
local aviso = texto(velha, "Vez do X", 0.1, 0.1, 0.8, 0.07)
local casas, vez, acabou = {}, "X", false
local linhas = {{1,2,3},{4,5,6},{7,8,9},{1,4,7},{2,5,8},{3,6,9},{1,5,9},{3,5,7}}
local nivel = 2 -- 1 fácil, 2 médio, 3 difícil, 4 duas pessoas
local function marcar(i)
	casas[i].Text = vez
	for _, l in ipairs(linhas) do
		if casas[l[1]].Text == vez and casas[l[2]].Text == vez and casas[l[3]].Text == vez then
			acabou = true
			aviso.Text = vez .. " venceu!"
			return
		end
	end
	local cheio = true
	for _, c in ipairs(casas) do if c.Text == "" then cheio = false end end
	if cheio then acabou, aviso.Text = true, "Empate!" return end
	vez = (vez == "X") and "O" or "X"
	aviso.Text = "Vez do " .. vez
end
-- acha a casa que completa uma linha para o símbolo
local function completar(simbolo)
	for _, l in ipairs(linhas) do
		local tem, livre = 0, nil
		for _, n in ipairs(l) do
			if casas[n].Text == simbolo then tem += 1
			elseif casas[n].Text == "" then livre = n end
		end
		if tem == 2 and livre then return livre end
	end
end
local function valor(v, outro) -- minimax
	for _, l in ipairs(linhas) do
		local a = casas[l[1]].Text
		if a ~= "" and a == casas[l[2]].Text and a == casas[l[3]].Text then return a == v and 1 or -1 end
	end
	local melhor
	for i, c in ipairs(casas) do
		if c.Text == "" then
			c.Text = v
			local n = -valor(outro, v)
			c.Text = ""
			if not melhor or n > melhor then melhor = n end
		end
	end
	return melhor or 0
end
local function jogadaIA()
	local livres, n = {}, nil
	for i, c in ipairs(casas) do if c.Text == "" then table.insert(livres, i) end end
	if nivel == 2 then
		n = completar("O") or completar("X")
	elseif nivel == 3 then
		local melhor = -2
		for _, i in ipairs(livres) do
			casas[i].Text = "O"
			local v = -valor("X", "O")
			casas[i].Text = ""
			if v > melhor then melhor, n = v, i end
		end
	end
	marcar(n or livres[math.random(#livres)])
end
for i = 1, 9 do
	local x, y = 0.08 + ((i - 1) % 3) * 0.29, 0.22 + math.floor((i - 1) / 3) * 0.17
	casas[i] = botao(velha, "", x, y, 0.26, 0.15, cinza, function()
		if acabou or casas[i].Text ~= "" then return end
		marcar(i)
		if nivel < 4 and not acabou then jogadaIA() end
	end)
end
local function reiniciar()
	for _, c in ipairs(casas) do c.Text = "" end
	vez, acabou, aviso.Text = "X", false, "Vez do X"
end
botao(velha, "Reiniciar", 0.25, 0.78, 0.5, 0.08, azul, reiniciar)
local nomes = {"IA fácil", "IA médio", "IA difícil", "2 jogadores"}
local modo
modo = botao(velha, nomes[2], 0.2, 0.89, 0.6, 0.08, verde, function()
	nivel = nivel % 4 + 1
	modo.Text = nomes[nivel]
	reiniciar()
end)

lembrar("velha", function()
	local c = {}
	for i = 1, 9 do c[i] = casas[i].Text end
	return {casas = c, vez = vez, acabou = acabou, nivel = nivel, aviso = aviso.Text}
end, function(v)
	for i = 1, 9 do casas[i].Text = v.casas[i] end
	vez, acabou, nivel, aviso.Text = v.vez, v.acabou, v.nivel, v.aviso
	modo.Text = nomes[nivel]
end)

-- Papel de parede: pesquisar, ver grande e colocar
do
	local papel = app("Papel", "🖼️", Color3.fromRGB(0, 150, 160))
	local fundo = redondo(criar("ImageLabel", visor, {BackgroundTransparency = 1, ZIndex = 0,
		ScaleType = Enum.ScaleType.Stretch, Size = UDim2.fromScale(1, 1)}), 0.11)
	-- o papel de parede fica só na tela inicial (e no bloqueio)
	local function conferirFundo() fundo.Visible = inicio.Visible end
	inicio:GetPropertyChangedSignal("Visible"):Connect(conferirFundo)
	conferirFundo()
	local termo = campo(papel, "Pesquisar ou ID", 0.06, 0.08, 0.66, 0.08)
	local grande = criar("ImageLabel", papel, {BackgroundColor3 = cinza, ScaleType = Enum.ScaleType.Crop,
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.18), Size = UDim2.fromScale(0.6, 0.38)})
	criar("UIAspectRatioConstraint", grande, {AspectRatio = 0.473})
	local aviso = texto(papel, "Pesquise e toque em uma foto", 0.05, 0.57, 0.9, 0.04)
	local grade = criar("ScrollingFrame", papel, {BackgroundTransparency = 1, BorderSizePixel = 0,
		Position = UDim2.fromScale(0.06, 0.62), Size = UDim2.fromScale(0.88, 0.26),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4})
	criar("UIGridLayout", grade, {CellSize = UDim2.fromOffset(52, 52), CellPadding = UDim2.fromOffset(4, 4)})
	local escolhido = ""
	local function miniatura(id)
		return "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420"
	end
	-- tenta a imagem original; se não carregar, usa a miniatura
	local function mostrarEm(rotulo, id)
		rotulo.Image = miniatura(id)
		task.spawn(function()
			local ok, original = pcall(function() return game:GetObjects("rbxassetid://" .. id)[1].Texture end)
			if not (ok and original) then return end
			local provider = game:GetService("ContentProvider")
			local carregou = false
			pcall(function()
				provider:PreloadAsync({original}, function(_, status)
					carregou = status == Enum.AssetFetchStatus.Success
				end)
			end)
			if carregou and rotulo.Image == miniatura(id) then rotulo.Image = original end
		end)
	end
	local function escolher(id)
		escolhido = id
		mostrarEm(grande, id)
		aviso.Text = "Gostou? Toque em Colocar"
	end
	local function pesquisar(palavra)
		local ids = {}
		local ok, erro = pcall(function()
			for _, r in ipairs(game:GetService("InsertService"):GetFreeDecals(palavra, 0)[1].Results) do
				table.insert(ids, r.AssetId)
			end
		end)
		if #ids == 0 then -- segunda tentativa, pela loja do Roblox
			ok, erro = pcall(function()
				local url = "https://apis.roblox.com/toolbox-service/v1/marketplace/13?limit=30&keyword="
					.. game:GetService("HttpService"):UrlEncode(palavra)
				for _, r in ipairs(game:GetService("HttpService"):JSONDecode(game:HttpGet(url)).data) do
					table.insert(ids, r.id)
				end
			end)
		end
		return ids, ok, erro
	end
	botao(papel, "🔍", 0.75, 0.08, 0.19, 0.08, verde, function()
		local palavra = termo.Text
		if palavra == "" then return end
		if palavra:match("^%d+$") then escolher(palavra) return end
		aviso.Text = "Pesquisando..."
		for _, c in ipairs(grade:GetChildren()) do
			if c:IsA("ImageButton") then c:Destroy() end
		end
		local ids, ok, erro = pesquisar(palavra)
		if #ids == 0 then
			if not ok then warn(erro) end
			aviso.Text = ok and "Nada encontrado" or "Pesquisa indisponível, digite o ID"
			return
		end
		for _, id in ipairs(ids) do
			local foto = criar("ImageButton", grade, {BackgroundColor3 = cinza, Image = miniatura(id)})
			foto.Activated:Connect(function() escolher(tostring(id)) end)
		end
		aviso.Text = "Toque em uma foto"
	end)
	botao(papel, "Colocar", 0.05, 0.9, 0.43, 0.08, verde, function()
		if escolhido == "" then aviso.Text = "Escolha uma foto primeiro" return end
		mostrarEm(fundo, escolhido)
		aviso.Text = "Papel de parede colocado!"
		pcall(writefile, "celular_fundo.txt", escolhido)
	end)
	botao(papel, "Tirar", 0.52, 0.9, 0.43, 0.08, cinza, function()
		fundo.Image, grande.Image, escolhido = "", "", ""
		pcall(writefile, "celular_fundo.txt", "")
	end)
	pcall(function()
		local id = isfile("celular_fundo.txt") and readfile("celular_fundo.txt"):match("%d+")
		if id then mostrarEm(fundo, id) end
	end)
end

-- Cronômetro
do
	local t = app("Cronômetro", "⏱️", cinza)
	local mostrador = texto(t, "00:00.0", 0.08, 0.2, 0.84, 0.18)
	local rodando, acumulado, desde = false, 0, 0
	botao(t, "Iniciar / Pausar", 0.1, 0.5, 0.8, 0.1, verde, function()
		if rodando then acumulado += os.clock() - desde else desde = os.clock() end
		rodando = not rodando
	end)
	lembrar("crono", function() return {acumulado, rodando} end, function(v)
	acumulado = v[1]
end)
botao(t, "Zerar", 0.1, 0.63, 0.8, 0.1, cinza, function() rodando, acumulado = false, 0 end)
	task.spawn(function()
		while gui.Parent do
			local v = acumulado + (rodando and os.clock() - desde or 0)
			if corpo.Visible and t.Visible then
				mostrador.Text = string.format("%02d:%04.1f", math.floor(v / 60), v % 60)
			end
			task.wait(0.1)
		end
	end)
end

-- Perfil (seu ou de outra pessoa)
local function lista_rolavel(pai, x, y, w, h)
	return criar("ScrollingFrame", pai, {BackgroundTransparency = 1, BorderSizePixel = 0,
		Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4})
end
do
	local pf = app("Perfil", "👤", azul)
	local nome = campo(pf, "Nome de usuário", 0.06, 0.08, 0.66, 0.07)
	local foto = redondo(criar("ImageLabel", pf, {BackgroundColor3 = cinza,
		Position = UDim2.fromScale(0.34, 0.17), Size = UDim2.fromScale(0.32, 0.18)}), 0.2)
	local rolagem = lista_rolavel(pf, 0.06, 0.37, 0.88, 0.61)
	local info = criar("TextLabel", rolagem, {BackgroundTransparency = 1, TextColor3 = branco, TextSize = 14,
		Font = Enum.Font.GothamMedium, TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, -8, 0, 0), TextXAlignment = Enum.TextXAlignment.Left, Text = ""})
	local pedido = 0
	local function ler(url)
		local ok, dados = pcall(function() return game:GetService("HttpService"):JSONDecode(game:HttpGet(url)) end)
		return ok and dados or {}
	end
	local function ver(usuario)
		pedido += 1
		local meu = pedido
		info.Text = "Carregando..."
		local id = player.UserId
		if usuario ~= "" then
			local ok, achado = pcall(function() return game:GetService("Players"):GetUserIdFromNameAsync(usuario) end)
			if not ok then info.Text = "Não achei esse usuário" return end
			id = achado
		end
		foto.Image = "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=420&h=420"
		local u = ler("https://users.roblox.com/v1/users/" .. id)
		local amigos = "https://friends.roblox.com/v1/users/" .. id
		local t = {(u.displayName or "?") .. " (@" .. (u.name or usuario) .. ")", "ID: " .. id,
			"Criada em: " .. tostring(u.created or "?"):sub(1, 10),
			"Seguidores: " .. tostring(ler(amigos .. "/followers/count").count or "?"),
			"Seguindo: " .. tostring(ler(amigos .. "/followings/count").count or "?"),
			"Amigos: " .. tostring(ler(amigos .. "/friends/count").count or "?"),
			"Sobre: " .. tostring(u.description or "")}
		local alguem
		pcall(function() alguem = game:GetService("Players"):GetPlayerByUserId(id) end)
		if id == player.UserId then alguem = player end
		if alguem then
			table.insert(t, "Está neste servidor")
			for _, pastaNome in ipairs({"Data", "leaderstats", "Backpack"}) do
				local pasta_ = alguem:FindFirstChild(pastaNome)
				if pasta_ then
					for _, v in ipairs(pasta_:GetChildren()) do
						if v:IsA("ValueBase") then table.insert(t, v.Name .. ": " .. tostring(v.Value))
						elseif v:IsA("Tool") then table.insert(t, "Item: " .. v.Name) end
					end
				end
			end
		end
		table.insert(t, "Jogos favoritos:")
		for _, j in ipairs(ler("https://games.roblox.com/v2/users/" .. id .. "/favorite/games?limit=10").data or {}) do
			table.insert(t, "• " .. j.name)
		end
		if meu == pedido then info.Text = table.concat(t, "\n") end
	end
	botao(pf, "🔍", 0.75, 0.08, 0.19, 0.07, verde, function() ver((nome.Text:gsub("[@%s]", ""))) end)
	task.spawn(ver, "")
end

-- Dado 3D
do
	local t = jogo("Dado 3D", "🎲", Color3.fromRGB(190, 60, 60))
	local vp = criar("ViewportFrame", t, {BackgroundTransparency = 1, Position = UDim2.fromScale(0.1, 0.1),
		Size = UDim2.fromScale(0.8, 0.45), Ambient = Color3.fromRGB(150, 150, 150),
		LightColor = branco, LightDirection = Vector3.new(-1, -1, -1)})
	local camera = criar("Camera", vp, {FieldOfView = 35, CFrame = CFrame.lookAt(Vector3.new(0, 0, 13), Vector3.zero)})
	vp.CurrentCamera = camera
	local modelo = criar("Model", vp, {})
	modelo.PrimaryPart = criar("Part", modelo, {Size = Vector3.new(4, 4, 4), Color = branco, Anchored = true,
		Material = Enum.Material.SmoothPlastic})
	local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
	local faces = {
		{Z, X, Y, {{0,0}}},
		{Y, X, Z, {{-1,-1},{1,1}}},
		{X, Z, Y, {{-1,-1},{0,0},{1,1}}},
		{-X, Z, Y, {{-1,-1},{-1,1},{1,-1},{1,1}}},
		{-Y, X, Z, {{-1,-1},{-1,1},{0,0},{1,-1},{1,1}}},
		{-Z, X, Y, {{-1,-1},{-1,0},{-1,1},{1,-1},{1,0},{1,1}}},
	}
	for _, f in ipairs(faces) do
		for _, p in ipairs(f[4]) do
			criar("Part", modelo, {Shape = Enum.PartType.Ball, Size = Vector3.one * 0.7, Anchored = true,
				Color = preto, Position = f[1] * 1.9 + f[2] * (p[1] * 1.1) + f[3] * (p[2] * 1.1)})
		end
	end
	local pi = math.pi
	local viradas = {CFrame.new(), CFrame.Angles(pi/2, 0, 0), CFrame.Angles(0, -pi/2, 0),
		CFrame.Angles(0, pi/2, 0), CFrame.Angles(-pi/2, 0, 0), CFrame.Angles(0, pi, 0)}
	local inclinacao = CFrame.Angles(0.35, -0.4, 0)
	modelo:PivotTo(inclinacao)
	local resultado = texto(t, "Toque para girar", 0.1, 0.57, 0.8, 0.07)
	local girando = false
	local function girar(n)
		if girando then return end
		girando = true
		resultado.Text = "Girando..."
		local minha, comeco = rodada, os.clock()
		repeat
			local k = math.min((os.clock() - comeco) / 2, 1)
			local resto = (1 - k) ^ 3 * pi * 6
			modelo:PivotTo(inclinacao * CFrame.Angles(resto, resto * 0.7, resto * 0.3) * viradas[n])
			task.wait()
		until k >= 1 or rodada ~= minha
		modelo:PivotTo(inclinacao * viradas[n])
		girando = false
		resultado.Text = "Saiu o " .. n .. "!"
	end
	botao(t, "Girar o dado", 0.15, 0.7, 0.7, 0.1, verde, function() girar(math.random(1, 6)) end)
end

-- Cena 3D usada pelos jogos
local function cena(t, olho, alvo)
	local vp = criar("ViewportFrame", t, {BackgroundColor3 = Color3.fromRGB(110, 190, 240),
		Position = UDim2.fromScale(0.02, 0.14), Size = UDim2.fromScale(0.96, 0.65),
		Ambient = Color3.fromRGB(170, 170, 170), LightColor = branco, LightDirection = Vector3.new(-1, -2, -1)})
	local camera = criar("Camera", vp, {FieldOfView = 60, CFrame = CFrame.lookAt(olho, alvo)})
	vp.CurrentCamera = camera
	local function peca(x, y, z, tx, ty, tz, cor, forma)
		return criar("Part", vp, {Anchored = true, Size = Vector3.new(tx, ty, tz), Color = cor,
			Position = Vector3.new(x, y, z), Shape = forma or Enum.PartType.Block})
	end
	return peca, vp
end

-- Corrida 3D nos trilhos
do
	local sub = jogo("Subway", "🛹", Color3.fromRGB(0, 160, 200))
	local placar = texto(sub, "", 0.05, 0.08, 0.9, 0.05)
	local peca = cena(sub, Vector3.new(0, 8, 11), Vector3.new(0, 1, -8))
	peca(0, -0.5, -25, 12, 1, 80, cinza)
	for _, x in ipairs({-2, 2}) do peca(x, 0.05, -25, 0.15, 0.1, 80, branco) end
	local corpoH = peca(0, 1.2, 0, 1.2, 1.6, 0.8, laranja)
	local cabeca = peca(0, 2.5, 0, 1, 1, 1, Color3.fromRGB(240, 200, 160), Enum.PartType.Ball)
	local faixa, altura, vy, atual, coisas = 0, 0, 0, 0, {}
	local function mover()
		corpoH.Position = Vector3.new(faixa * 4, 1.2 + altura, 0)
		cabeca.Position = Vector3.new(faixa * 4, 2.5 + altura, 0)
	end
	local function ir(d) faixa = math.clamp(faixa + d, -1, 1) mover() end
	botao(sub, "◀", 0.04, 0.81, 0.28, 0.09, azul, function() ir(-1) end)
	botao(sub, "⬆ Pular", 0.36, 0.81, 0.28, 0.09, laranja, function() if altura == 0 then vy = 14 end end)
	botao(sub, "▶", 0.68, 0.81, 0.28, 0.09, azul, function() ir(1) end)
	botao(sub, "Começar", 0.25, 0.92, 0.5, 0.07, verde, function()
		atual += 1
		local partida, minha = atual, rodada
		for _, c in ipairs(coisas) do c.p:Destroy() end
		coisas, faixa, altura, vy = {}, 0, 0, 0
		task.spawn(function()
			local pontos, moedas, espera, vivo = 0, 0, 0, true
			while vivo and partida == atual and minha == rodada do
				local dt = math.min(task.wait(), 0.05)
				local vel = 18 + pontos * 0.3
				vy -= 36 * dt
				altura = math.max(0, altura + vy * dt)
				if altura == 0 then vy = 0 end
				mover()
				espera -= dt * vel
				if espera <= 0 then
					espera = 13
					local lane, tipo = math.random(-1, 1), math.random(1, 4)
					local c = {lane = lane, z = -55}
					if tipo <= 2 then
						c.tipo, c.y = "moeda", 1.5
						c.p = peca(lane * 4, c.y, c.z, 0.3, 1.4, 1.4, Color3.fromRGB(255, 215, 0), Enum.PartType.Cylinder)
					elseif tipo == 3 then
						c.tipo, c.y = "barreira", 0.6
						c.p = peca(lane * 4, c.y, c.z, 3, 1.2, 0.6, Color3.fromRGB(220, 50, 50))
					else
						c.tipo, c.y = "trem", 2
						c.p = peca(lane * 4, c.y, c.z, 3, 4, 7, azul)
					end
					table.insert(coisas, c)
				end
				for i = #coisas, 1, -1 do
					local c = coisas[i]
					c.z += vel * dt
					c.p.Position = Vector3.new(c.lane * 4, c.y, c.z)
					local perto = c.lane == faixa and math.abs(c.z) < (c.tipo == "trem" and 3.8 or 1)
					local sumir = c.z > 8
					if perto and c.tipo == "moeda" then
						moedas += 1
						pontos += 5
						sumir = true
					elseif perto and (c.tipo == "trem" or altura < 1.3) then
						vivo = false
					end
					if sumir then
						if c.z > 8 and c.tipo ~= "moeda" then pontos += 1 end
						c.p:Destroy()
						table.remove(coisas, i)
					end
				end
				placar.Text = (vivo and "" or "Bateu! ") .. "Pontos: " .. pontos .. "  🪙 " .. moedas
			end
		end)
	end)
end

-- Duelo (estilo Supreme Duelist)
do
local du = jogo("Duelo", "⚔️", Color3.fromRGB(180, 60, 60))
local aviso = texto(du, "Escolha o modo e comece", 0.05, 0.08, 0.9, 0.05)
local vidas = texto(du, "", 0.05, 0.14, 0.9, 0.05)
local peca, vp = cena(du, Vector3.new(0, 7, 17), Vector3.new(0, 2, 0))
vp.Position, vp.Size = UDim2.fromScale(0.02, 0.2), UDim2.fromScale(0.96, 0.32)
peca(0, -0.5, 0, 18, 1, 8, Color3.fromRGB(190, 160, 110))
local pele = Color3.fromRGB(240, 200, 160)
local function boneco(cor, lado)
	local partes = {}
	local function p(dx, y, tx, ty, c, forma)
		table.insert(partes, {p = peca(0, y, 0, tx, ty, tx, c, forma), dx = dx, y = y})
	end
	p(-0.35, 0.7, 0.5, 1.4, preto)
	p(0.35, 0.7, 0.5, 1.4, preto)
	p(0, 2.2, 1.3, 1.6, cor)
	p(0, 3.6, 1.1, 1.1, pele, Enum.PartType.Ball)
	p(lado * 1.2, 2.9, 0.2, 2.2, branco) -- espada
	return partes
end
local bonecos = {boneco(azul, 1), boneco(Color3.fromRGB(200, 50, 50), -1)}
local x, hp, recarga, vivo, nivel, atual = {0.05, 0.77}, {100, 100}, {0, 0}, false, 2, 0
local alto = {0, 0}
local function desenhar()
	for i = 1, 2 do
		for _, b in ipairs(bonecos[i]) do
			b.p.Position = Vector3.new((x[i] - 0.41) * 14 + b.dx, b.y + alto[i] * 7, 0)
		end
	end
	vidas.Text = "Azul " .. hp[1] .. "  x  " .. hp[2] .. " Vermelho"
end
local function andar(i, d)
	if vivo then
		x[i] = math.clamp(x[i] + d, 0, 0.82)
		desenhar()
	end
end
local function atacar(i)
	if not vivo or os.clock() < recarga[i] then return end
	recarga[i] = os.clock() + 0.4
	if math.abs(x[1] - x[2]) <= 0.2 and math.abs(alto[1] - alto[2]) < 0.2 then
		local outro = 3 - i
		hp[outro] = math.max(0, hp[outro] - 10)
		aviso.Text = (i == 1 and "Azul" or "Vermelho") .. " acertou!"
		if hp[outro] == 0 then
			vivo = false
			aviso.Text = (i == 1 and "Azul" or "Vermelho") .. " venceu!"
		end
		desenhar()
	end
end
local function controles(i, y, cor)
	botao(du, "◀", 0.05, y, 0.27, 0.08, cor, function()
		if i == 1 or nivel == 4 then andar(i, -0.08) end
	end)
	botao(du, "⚔️", 0.365, y, 0.27, 0.08, cor, function()
		if i == 1 or nivel == 4 then atacar(i) end
	end)
	botao(du, "▶", 0.68, y, 0.27, 0.08, cor, function()
		if i == 1 or nivel == 4 then andar(i, 0.08) end
	end)
end
local function pular(i)
	if not vivo or alto[i] > 0 then return end
	alto[i] = 0.45
	desenhar()
	task.delay(0.6, function()
		alto[i] = 0
		desenhar()
	end)
end
botao(du, "⬆ Azul", 0.05, 0.71, 0.43, 0.07, azul, function() pular(1) end)
botao(du, "⬆ Vermelho", 0.52, 0.71, 0.43, 0.07, Color3.fromRGB(190, 50, 50), function()
	if nivel == 4 then pular(2) end
end)
controles(1, 0.53, azul)
controles(2, 0.62, Color3.fromRGB(190, 50, 50)) -- só no modo 2 jogadores
local nomes = {"IA fácil", "IA médio", "IA difícil", "2 jogadores"}
local modo
modo = botao(du, nomes[2], 0.15, 0.79, 0.7, 0.07, cinza, function()
	nivel = nivel % 4 + 1
	modo.Text = nomes[nivel]
	vivo = false
	atual += 1
end)
botao(du, "Começar", 0.2, 0.87, 0.6, 0.09, verde, function()
	atual += 1
	local partida, minha = atual, rodada
	x, hp, recarga, vivo = {0.05, 0.77}, {100, 100}, {0, 0}, true
	aviso.Text = "Lutem!"
	desenhar()
	task.spawn(function()
		while vivo and nivel < 4 and partida == atual and minha == rodada do
			task.wait(({0.9, 0.6, 0.45})[nivel])
			if partida ~= atual or minha ~= rodada then break end
			if nivel > 1 and math.random() < 0.1 * nivel then pular(2) end
			if math.abs(x[1] - x[2]) > 0.2 then
				andar(2, x[1] < x[2] and -0.08 or 0.08)
			else
				atacar(2)
			end
		end
	end)
end)
end

-- Batalha aérea 3D
do
	local av = jogo("Aviões", "✈️", Color3.fromRGB(40, 110, 190))
	local placar = texto(av, "", 0.05, 0.08, 0.9, 0.05)
	local peca = cena(av, Vector3.new(0, 26, 17), Vector3.new(0, 0, -6))
	peca(0, -3, -10, 60, 1, 80, Color3.fromRGB(30, 100, 170))
	local nave = {peca(0, 0, 8, 0.9, 0.8, 3, branco), peca(0, 0, 8.3, 4, 0.2, 0.9, laranja),
		peca(0, 0.4, 9.3, 1.6, 0.2, 0.6, laranja)}
	local x, atual, coisas = 0, 0, {}
	local function mover(d)
		x = math.clamp(x + d, -8, 8)
		nave[1].Position = Vector3.new(x, 0, 8)
		nave[2].Position = Vector3.new(x, 0, 8.3)
		nave[3].Position = Vector3.new(x, 0.4, 9.3)
	end
	botao(av, "◀", 0.05, 0.81, 0.43, 0.09, azul, function() mover(-2) end)
	botao(av, "▶", 0.52, 0.81, 0.43, 0.09, azul, function() mover(2) end)
	botao(av, "Começar", 0.25, 0.92, 0.5, 0.07, verde, function()
		atual += 1
		local partida, minha = atual, rodada
		for _, c in ipairs(coisas) do c.p:Destroy() end
		coisas = {}
		mover(-x)
		task.spawn(function()
			local pontos, vidas, armas, tTiro, tInimigo, tBonus = 0, 3, 1, 0, 0, 4
			local function nova(tipo, px, z, vx, vz, tam, cor, forma)
				table.insert(coisas, {tipo = tipo, x = px, z = z, vx = vx, vz = vz,
					p = peca(px, 0, z, tam, tam * 0.6, tam, cor, forma)})
			end
			while vidas > 0 and partida == atual and minha == rodada do
				local dt = math.min(task.wait(), 0.05)
				tTiro -= dt
				tInimigo -= dt
				tBonus -= dt
				if tTiro <= 0 then
					tTiro = 0.25
					for n = 1, armas do
						local lado = n - (armas + 1) / 2
						nova("tiro", x + lado, 6, lado * 3, -30, 0.5, Color3.fromRGB(255, 240, 80))
					end
				end
				if tInimigo <= 0 then
					tInimigo = math.max(0.45, 1.1 - pontos * 0.02)
					nova("inimigo", math.random(-8, 8), -28, 0, 7 + pontos * 0.1, 2.2, Color3.fromRGB(200, 50, 50))
				end
				if tBonus <= 0 then
					tBonus = 6
					local vida = math.random(1, 4) == 1
					nova(vida and "vida" or "arma", math.random(-8, 8), -28, 0, 9, 1.8,
						vida and verde or laranja, Enum.PartType.Ball)
				end
				for _, c in ipairs(coisas) do
					c.x += c.vx * dt
					c.z += c.vz * dt
					c.p.Position = Vector3.new(c.x, 0, c.z)
					if c.z < -30 or c.z > 12 then c.morta = true end
					if c.tipo == "tiro" then
						for _, e in ipairs(coisas) do
							if e.tipo == "inimigo" and not e.morta and math.abs(e.x - c.x) < 1.5
								and math.abs(e.z - c.z) < 1.5 then
								e.morta, c.morta = true, true
								pontos += 1
								break
							end
						end
					elseif math.abs(c.x - x) < 2 and math.abs(c.z - 8) < 1.6 and not c.morta then
						c.morta = true
						if c.tipo == "arma" then armas = math.min(5, armas + 1)
						elseif c.tipo == "vida" then vidas += 1
						else vidas -= 1 armas = math.max(1, armas - 1) end
					elseif c.tipo == "inimigo" and c.z > 12 then
						vidas -= 1
					end
				end
				for i = #coisas, 1, -1 do
					if coisas[i].morta then
						coisas[i].p:Destroy()
						table.remove(coisas, i)
					end
				end
				placar.Text = (vidas > 0 and "" or "Fim! ") .. "Pontos: " .. pontos .. "  ❤️ " .. math.max(0, vidas) .. "  🔫 " .. armas
			end
		end)
	end)
end

-- Tom, o gato virtual
do
local tm = jogo("Tom", "🐱", Color3.fromRGB(140, 140, 150))
local status = texto(tm, "", 0.05, 0.09, 0.9, 0.05)
local peca, vp = cena(tm, Vector3.new(0, 4, 12), Vector3.new(0, 2.6, 0))
vp.Position, vp.Size = UDim2.fromScale(0.1, 0.15), UDim2.fromScale(0.8, 0.32)
local pelo, rosa = Color3.fromRGB(150, 150, 160), Color3.fromRGB(255, 150, 170)
local gatoPartes = {}
local function g(x, y, z, tx, ty, tz, cor, forma)
	local p = peca(x, y, z, tx, ty, tz, cor, forma)
	table.insert(gatoPartes, {p = p, pos = Vector3.new(x, y, z)})
	return p
end
local B = Enum.PartType.Ball
g(0, 1.4, 0, 2.2, 2.6, 1.6, pelo)
g(0, 1.2, 0.82, 1.4, 1.8, 0.1, branco)
g(0, 3.9, 0, 2.8, 2.8, 2.8, pelo, B)
for _, lado in ipairs({-1, 1}) do
	g(lado * 0.85, 5.3, 0, 0.7, 0.9, 0.4, pelo)
	g(lado * 0.5, 4.2, 1.25, 0.6, 0.6, 0.6, verde, B)
	g(lado * 0.5, 4.2, 1.52, 0.25, 0.25, 0.25, preto, B)
	g(lado * 0.7, 0.2, 0.7, 0.8, 0.5, 1, branco)
end
g(0, 3.6, 1.4, 0.35, 0.3, 0.3, rosa, B)
local boca = g(0, 3.15, 1.25, 0.7, 0.15, 0.2, preto)
g(1.6, 1.4, -0.6, 0.4, 2.4, 0.4, pelo)
local gato = criar("TextButton", tm, {Text = "", BackgroundTransparency = 1,
	Position = vp.Position, Size = vp.Size, ZIndex = 3})
local fora = Vector3.new(0, -40, 0)
local carne = peca(0, -40, 0, 1.3, 1, 1, Color3.fromRGB(150, 70, 40), Enum.PartType.Ball)
local osso = peca(0, -40, 0, 1.2, 0.3, 0.3, branco)
local cama = peca(0, -40, 0, 8, 0.6, 3, Color3.fromRGB(190, 50, 60))
local travesseiro = peca(0, -40, 0, 1.8, 0.5, 2.6, branco)
local function pose(base)
	for _, c in ipairs(gatoPartes) do c.p.CFrame = base * CFrame.new(c.pos) end
end
local animacao = 0
local function animar(tipo)
	animacao += 1
	local minha = animacao
	carne.Position, osso.Position, cama.Position, travesseiro.Position = fora, fora, fora, fora
	pose(CFrame.new())
	task.spawn(function()
		local comeco = os.clock()
		while minha == animacao and os.clock() - comeco < 3 and gui.Parent do
			local t = os.clock() - comeco
			if tipo == "comer" then
				local y = 3 - math.min(t, 1) * 0.1
				carne.Position, osso.Position = Vector3.new(0, y, 2), Vector3.new(0.9, y, 2)
				carne.Size = Vector3.one * math.max(0.2, 1.3 - t * 0.4)
				boca.Size = Vector3.new(0.7, math.floor(t * 6) % 2 == 0 and 0.6 or 0.15, 0.2)
			elseif tipo == "correr" then
				pose(CFrame.new(math.sin(t * 4) * 2.5, math.abs(math.sin(t * 12)) * 0.5, 0) * CFrame.Angles(0, t * 7, 0))
			elseif tipo == "dormir" then
				cama.Position, travesseiro.Position = Vector3.new(0, 0.2, 0), Vector3.new(2.8, 0.8, 0)
				pose(CFrame.new(-2.8, 1.6, 0) * CFrame.Angles(0, 0, math.rad(-90)))
			else
				pose(CFrame.new(0, math.abs(math.sin(t * 8)) * 0.4, 0))
			end
			task.wait()
		end
		if minha == animacao then
			carne.Position, osso.Position, cama.Position, travesseiro.Position = fora, fora, fora, fora
			boca.Size = Vector3.new(0.7, 0.15, 0.2)
			pose(CFrame.new())
		end
	end)
end
local balao = texto(tm, "Oi! Eu sou o Tom.", 0.08, 0.48, 0.84, 0.08)
local miado = criar("Sound", gui, {SoundId = "rbxasset://sounds/electronicpingshort.wav"})
local fome, alegria, energia = 80, 80, 80
local function atualizar()
	fome, alegria, energia = math.clamp(fome, 0, 100), math.clamp(alegria, 0, 100), math.clamp(energia, 0, 100)
	status.Text = "🍖 " .. fome .. "   😊 " .. alegria .. "   ⚡ " .. energia
end
local function reagir(cara, frase, tipo)
	balao.Text = cara .. " " .. frase
	miado.PlaybackSpeed = 1.6
	miado:Play()
	atualizar()
	animar(tipo)
end
gato.Activated:Connect(function() alegria += 5 reagir("😻", "Ronrom...") end)
botao(tm, "🍖 Comida", 0.05, 0.58, 0.43, 0.09, laranja, function() fome += 20 reagir("😋", "Que delícia!", "comer") end)
botao(tm, "⚽ Brincar", 0.52, 0.58, 0.43, 0.09, verde, function()
	alegria += 20
	energia -= 10
	reagir("😹", "De novo!", "correr")
end)
botao(tm, "💤 Dormir", 0.25, 0.69, 0.5, 0.09, azul, function() energia += 30 reagir("😴", "Zzz...", "dormir") end)
local fala = campo(tm, "Fale com o Tom", 0.05, 0.82, 0.68, 0.09)
lembrar("tom", function() return {fome, alegria, energia} end, function(v)
	fome, alegria, energia = v[1], v[2], v[3]
end)
botao(tm, "➤", 0.76, 0.82, 0.19, 0.09, verde, function()
	if fala.Text == "" then return end
	reagir("😺", fala.Text .. ", miau!") -- o Tom repete o que você escreveu
	fala.Text = ""
end)
atualizar()
task.spawn(function()
	while gui.Parent do
		task.wait(10)
		fome -= 3
		alegria -= 2
		energia -= 1
		atualizar()
	end
end)
end

-- Xadrez (peão vira rainha)
do
local xad = jogo("Xadrez", "♞", Color3.fromRGB(110, 80, 50))
local aviso = texto(xad, "", 0.05, 0.09, 0.9, 0.05)
local quadro = criar("Frame", xad, {Position = UDim2.fromScale(0.02, 0.16), Size = UDim2.fromScale(0.96, 0.53)})
criar("UIAspectRatioConstraint", quadro, {})
local icones = {p = "♟", n = "♞", b = "♝", r = "♜", q = "♛", k = "♚"}
local pesos = {p = 10, n = 30, b = 32, r = 50, q = 90, k = 10000}
local retas, diag = {{1,0},{-1,0},{0,1},{0,-1}}, {{1,1},{1,-1},{-1,1},{-1,-1}}
local cavalo = {{1,2},{2,1},{-1,2},{-2,1},{1,-2},{2,-1},{-1,-2},{-2,-1}}
local todas = {{1,0},{-1,0},{0,1},{0,-1},{1,1},{1,-1},{-1,1},{-1,-1}}
local b, casas, sel, vez, nivel, partida, fim = {}, {}, nil, true, 2, 0, false
local ep, mexeu = nil, {}

local function branca(p) return p == p:upper() end
local function lances(brancas)
	local l = {}
	for i = 1, 64 do
		local p = b[i]
		if p ~= "" and branca(p) == brancas then
			local c, r, t = (i - 1) % 8, math.floor((i - 1) / 8), p:lower()
			local function tenta(x, y)
				if x < 0 or x > 7 or y < 0 or y > 7 then return false end
				local j = y * 8 + x + 1
				if b[j] == "" then table.insert(l, {i, j}) return true end
				if branca(b[j]) ~= brancas then table.insert(l, {i, j}) end
				return false
			end
			if t == "p" then
				local d = brancas and -1 or 1
				local y = r + d
				if y >= 0 and y <= 7 then
					if b[y * 8 + c + 1] == "" then
						table.insert(l, {i, y * 8 + c + 1})
						if r == (brancas and 6 or 1) and b[(y + d) * 8 + c + 1] == "" then
							table.insert(l, {i, (y + d) * 8 + c + 1})
						end
					end
					for _, x in ipairs({c - 1, c + 1}) do
						local alvo = x >= 0 and x <= 7 and b[y * 8 + x + 1]
						if (alvo and alvo ~= "" and branca(alvo) ~= brancas) or (alvo == "" and ep == y * 8 + x + 1) then table.insert(l, {i, y * 8 + x + 1}) end
					end
				end
			elseif t == "n" or t == "k" then
				for _, d in ipairs(t == "n" and cavalo or todas) do tenta(c + d[1], r + d[2]) end
			else
				for _, d in ipairs(t == "r" and retas or t == "b" and diag or todas) do
					local k = 1
					while tenta(c + d[1] * k, r + d[2] * k) do k += 1 end
				end
			end
		end
	end
	return l
end
local function fazer(m)
	local o, d = m[1], m[2]
	local de, para = b[o], b[d]
	local t, nova = de:lower(), de
	local epAntes, mo, md = ep, mexeu[o], mexeu[d]
	local passado, torreDe, torrePara
	if t == "p" then
		if d <= 8 or d > 56 then nova = branca(de) and "Q" or "q" end
		if d == ep and para == "" and (d - o) % 8 ~= 0 then
			passado = d + (branca(de) and 8 or -8)
		end
	elseif t == "k" and math.abs(d - o) == 2 then
		torreDe, torrePara = d > o and o + 3 or o - 4, (o + d) / 2
	end
	ep = (t == "p" and math.abs(d - o) == 16) and (o + d) / 2 or nil
	b[d], b[o] = nova, ""
	mexeu[o], mexeu[d] = true, true
	local peao = passado and b[passado]
	if passado then b[passado] = "" end
	if torreDe then b[torrePara], b[torreDe] = b[torreDe], "" end
	return function()
		b[o], b[d] = de, para
		if passado then b[passado] = peao end
		if torreDe then b[torreDe], b[torrePara] = b[torrePara], "" end
		ep, mexeu[o], mexeu[d] = epAntes, mo, md
	end
end
local function emXeque(brancas)
	for _, m in ipairs(lances(not brancas)) do
		if b[m[2]]:lower() == "k" then return true end
	end
	return false
end
local function legais(brancas)
	local l = {}
	for _, m in ipairs(lances(brancas)) do
		local desfaz = fazer(m)
		if not emXeque(brancas) then table.insert(l, m) end
		desfaz()
	end
	-- roque: rei e torre parados, caminho livre e sem passar por xeque
	local k = brancas and 61 or 5
	if b[k] == (brancas and "K" or "k") and not mexeu[k] and not emXeque(brancas) then
		for _, lado in ipairs({{3, 1}, {-4, -1}}) do
			local torre, d = k + lado[1], lado[2]
			local livre = b[torre] == (brancas and "R" or "r") and not mexeu[torre]
			for c = k + d, torre - d, d do
				if b[c] ~= "" then livre = false end
			end
			if livre then
				local passa = fazer({k, k + d})
				local atacado = emXeque(brancas)
				passa()
				local desfaz = fazer({k, k + 2 * d})
				if not atacado and not emXeque(brancas) then table.insert(l, {k, k + 2 * d}) end
				desfaz()
			end
		end
	end
	return l
end
local function busca(brancas, prof, alfa, beta)
	if prof == 0 then
		local n = 0
		for i = 1, 64 do
			local p = b[i]
			if p ~= "" then n += (branca(p) == brancas and 1 or -1) * pesos[p:lower()] end
		end
		return n
	end
	for _, m in ipairs(lances(brancas)) do
		if b[m[2]]:lower() == "k" then return 10000 + prof end
		local desfaz = fazer(m)
		local v = -busca(not brancas, prof - 1, -beta, -alfa)
		desfaz()
		if v > alfa then alfa = v end
		if alfa >= beta then break end
	end
	return alfa
end
local function desenhar(marcas)
	for i = 1, 64 do
		local p = b[i]
		casas[i].Text = p ~= "" and icones[p:lower()] or ""
		casas[i].TextColor3 = (p ~= "" and branca(p)) and branco or preto
		local escura = ((i - 1) % 8 + math.floor((i - 1) / 8)) % 2 == 1
		casas[i].BackgroundColor3 = (marcas and marcas[i]) and verde
			or (escura and Color3.fromRGB(150, 105, 70) or Color3.fromRGB(215, 185, 140))
	end
end
local function estado_xadrez()
	if #legais(vez) == 0 then
		fim = true
		aviso.Text = emXeque(vez) and ("Xeque-mate! " .. (vez and "Pretas" or "Brancas") .. " vencem") or "Empate!"
	else
		aviso.Text = (vez and "Vez das brancas" or "Vez das pretas") .. (emXeque(vez) and " (xeque!)" or "")
	end
end
local function jogadaIA()
	local minha = partida
	aviso.Text = "IA pensando..."
	task.wait(0.3)
	if minha ~= partida then return end
	local l = legais(false)
	local escolha = l[math.random(#l)]
	if nivel > 1 then
		local melhor = -1e9
		for _, m in ipairs(l) do
			local desfaz = fazer(m)
			local v = -busca(true, nivel - 1, -1e9, 1e9) + math.random()
			desfaz()
			if v > melhor then melhor, escolha = v, m end
		end
	end
	fazer(escolha)
	vez = true
	desenhar()
	estado_xadrez()
end
local function novo()
	partida += 1
	sel, vez, fim = nil, true, false
	ep, mexeu = nil, {}
	local fila = {"r","n","b","q","k","b","n","r"}
	for i = 1, 64 do b[i] = "" end
	for c = 1, 8 do
		b[c], b[c + 8], b[c + 48], b[c + 56] = fila[c], "p", "P", fila[c]:upper()
	end
	desenhar()
	estado_xadrez()
end
for i = 1, 64 do
	casas[i] = criar("TextButton", quadro, {BorderSizePixel = 0, TextScaled = true,
		Size = UDim2.fromScale(0.125, 0.125),
		Position = UDim2.fromScale((i - 1) % 8 * 0.125, math.floor((i - 1) / 8) * 0.125)})
	casas[i].Activated:Connect(function()
		if fim or (nivel < 4 and not vez) then return end
		if sel then
			for _, m in ipairs(legais(vez)) do
				if m[1] == sel and m[2] == i then
					fazer(m)
					sel, vez = nil, not vez
					desenhar()
					estado_xadrez()
					if nivel < 4 and not fim then jogadaIA() end
					return
				end
			end
		end
		sel = nil
		local marcas = {}
		if b[i] ~= "" and branca(b[i]) == vez then
			sel, marcas[i] = i, true
			for _, m in ipairs(legais(vez)) do if m[1] == i then marcas[m[2]] = true end end
		end
		desenhar(marcas)
	end)
end
local nomes = {"IA fácil", "IA médio", "IA difícil", "2 jogadores"}
local modo
modo = botao(xad, nomes[2], 0.1, 0.73, 0.8, 0.08, azul, function()
	nivel = nivel % 4 + 1
	modo.Text = nomes[nivel]
	novo()
end)
botao(xad, "Reiniciar", 0.1, 0.84, 0.8, 0.08, cinza, novo)
novo()
lembrar("xadrez", function()
	local m = {}
	for k in pairs(mexeu) do if mexeu[k] then table.insert(m, k) end end
	return {b = b, vez = vez, fim = fim, ep = ep, m = m}
end, function(v)
	for i = 1, 64 do b[i] = v.b[i] end
	vez, fim, ep, mexeu = v.vez, v.fim, v.ep, {}
	for _, k in ipairs(v.m) do mexeu[k] = true end
	desenhar()
	estado_xadrez()
end)
end

-- Block Blast: escolha uma peça e toque onde ela começa
do
local bb = jogo("Block Blast", "🧱", laranja)
local placar = texto(bb, "", 0.05, 0.09, 0.9, 0.05)
local quadro = criar("Frame", bb, {BackgroundTransparency = 1,
	Position = UDim2.fromScale(0.02, 0.16), Size = UDim2.fromScale(0.96, 0.53)})
criar("UIAspectRatioConstraint", quadro, {})
local formas = {{"X"}, {"XX"}, {"XXX"}, {"XXXX"}, {"X","X"}, {"X","X","X"}, {"XX","XX"},
	{"X.","XX"}, {"XX",".X"}, {"XXX",".X."}, {"XXX","XXX","XXX"}}
local cel, pecas, btn, sel, pontos = {}, {}, {}, nil, 0
local combo, cores = 0, {laranja, azul, verde, Color3.fromRGB(175, 82, 222), Color3.fromRGB(255, 69, 58)}
local function cabe(f, x, y)
	for r, linha in ipairs(f) do
		for c = 1, #linha do
			if linha:sub(c, c) == "X" then
				local cx, cy = x + c - 1, y + r - 1
				if cx > 8 or cy > 8 or cel[(cy - 1) * 8 + cx].cheia then return false end
			end
		end
	end
	return true
end
local function pintar(i, cheia)
	cel[i].cheia = cheia
	cel[i].b.BackgroundColor3 = cheia and cores[sel or 1] or cinza
end
local function mostrarPecas()
	for i = 1, 3 do
		btn[i].Text = pecas[i] and table.concat(pecas[i], "\n"):gsub("X", "■"):gsub("%.", "□") or ""
		btn[i].BackgroundColor3 = sel == i and verde or cinza
	end
end
local function sortear()
	for i = 1, 3 do pecas[i] = formas[math.random(#formas)] end
end
local function conferir()
	for i = 1, 3 do
		if pecas[i] then
			for y = 1, 8 do for x = 1, 8 do
				if cabe(pecas[i], x, y) then return end
			end end
		end
	end
	placar.Text = "Fim de jogo! Pontos: " .. pontos
end
local function jogar(x, y)
	local f = sel and pecas[sel]
	if not f or not cabe(f, x, y) then return end
	for r, linha in ipairs(f) do
		for c = 1, #linha do
			if linha:sub(c, c) == "X" then pintar((y + r - 2) * 8 + x + c - 1, true) cel[(y + r - 2) * 8 + x + c - 1].b.BackgroundColor3 = cores[(#f + #f[1]) % #cores + 1] pontos += 1 end
		end
	end
	local limpar = {}
	for a = 1, 8 do
		local lin, col = true, true
		for k = 1, 8 do
			lin = lin and cel[(a - 1) * 8 + k].cheia
			col = col and cel[(k - 1) * 8 + a].cheia
		end
		for k = 1, 8 do
			if lin then limpar[(a - 1) * 8 + k] = true end
			if col then limpar[(k - 1) * 8 + a] = true end
		end
	end
	combo = next(limpar) and combo + 1 or 0
	for i in pairs(limpar) do pintar(i, false) pontos += 2 * combo end
	pecas[sel], sel = false, nil
	if not (pecas[1] or pecas[2] or pecas[3]) then sortear() end
	placar.Text = "Pontos: " .. pontos .. (combo > 1 and "  Combo x" .. combo or "")
	mostrarPecas()
	conferir()
end
for i = 1, 64 do
	local x, y = (i - 1) % 8 + 1, math.floor((i - 1) / 8) + 1
	cel[i] = {b = botao(quadro, "", (x - 1) * 0.125, (y - 1) * 0.125, 0.118, 0.118, cinza, function() jogar(x, y) end)}
end
for i = 1, 3 do
	btn[i] = botao(bb, "", 0.04 + (i - 1) * 0.32, 0.72, 0.28, 0.13, cinza, function()
		if pecas[i] then sel = i mostrarPecas() end
	end)
end
local function novo()
	for i = 1, 64 do pintar(i, false) end
	pontos, sel, combo = 0, nil, 0
	placar.Text = "Pontos: 0"
	sortear()
	mostrarPecas()
end
botao(bb, "Reiniciar", 0.25, 0.89, 0.5, 0.08, azul, novo)
novo()
lembrar("bloco", function()
	local c, f = {}, {}
	for i = 1, 64 do c[i] = cel[i].cheia and 1 or 0 end
	for i = 1, 3 do f[i] = pecas[i] and table.concat(pecas[i], ",") or "" end
	return {c = c, f = f, pontos = pontos}
end, function(v)
	for i = 1, 64 do pintar(i, v.c[i] == 1) end
	for i = 1, 3 do
		local peca = {}
		for linha in v.f[i]:gmatch("[^,]+") do table.insert(peca, linha) end
		pecas[i] = #peca > 0 and peca or false
	end
	pontos = v.pontos
	placar.Text = "Pontos: " .. pontos
	mostrarPecas()
end)
end

-- Magic Tiles: toque nas peças pretas antes de passarem
do
local mt = jogo("Magic Tiles", "🎹", Color3.fromRGB(40, 40, 40))
local placar = texto(mt, "Escolha uma música", 0.05, 0.08, 0.9, 0.05)
local idm = campo(mt, "ID da música", 0.08, 0.14, 0.84, 0.07)
local pista = criar("Frame", mt, {BackgroundColor3 = branco, ClipsDescendants = true,
	Position = UDim2.fromScale(0.05, 0.31), Size = UDim2.fromScale(0.9, 0.68)})
botao(mt, "🔍", 0.82, 0.08, 0.14, 0.055, azul, function()
	retorno.escolher = function(id)
		idm.Text = tostring(id)
		som:Stop()
		mostrar("Magic Tiles")
		placar.Text = "Música escolhida! Toque em Começar"
	end
	mostrar("pesquisa")
end)
local nota = criar("Sound", gui, {SoundId = "rbxasset://sounds/electronicpingshort.wav", Volume = 1})
local escala = {1, 1.12, 1.26, 1.33, 1.5, 1.68}
botao(mt, "▶ Começar", 0.2, 0.22, 0.6, 0.07, verde, function()
	mostrar("Magic Tiles")
	local minha = rodada
	pista:ClearAllChildren()
	local id = idm.Text:match("%d+") or caixa.Text:match("%d+")
	som:Stop()
	if id then som.SoundId = "rbxassetid://" .. id end
	local pontos, vivo, lista, espera = 0, true, {}, 0
	local comecou, ultimo = false, 0
	placar.Text = "Pontos: 0"
	task.spawn(function()
		while vivo and minha == rodada do
			local dt = math.min(task.wait(), 0.05)
			local vel = 0.45 + pontos * 0.008
			espera -= dt * vel
			if espera <= 0 then
				espera = 0.3
				local t = criar("TextButton", pista, {Text = "", BackgroundColor3 = preto,
					Size = UDim2.fromScale(0.25, 0.25), Position = UDim2.fromScale(math.random(0, 3) * 0.25, -0.25)})
				table.insert(lista, t)
				t.InputBegan:Connect(function(toque)
					if toque.UserInputType ~= Enum.UserInputType.Touch
						and toque.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
					local i = table.find(lista, t)
					if not (vivo and i) then return end
					table.remove(lista, i)
					t:Destroy()
					pontos += 1
					placar.Text = "Pontos: " .. pontos
					ultimo = os.clock()
					if id and som.TimeLength > 0 then
						if not comecou then
							comecou = true
							som:Play()
						elseif not som.IsPlaying then
							som:Resume()
						end
					else
						nota.PlaybackSpeed = escala[(pontos - 1) % #escala + 1]
						nota:Play()
						if id then placar.Text = "Pontos: " .. pontos .. " (ID não carregou)" end
					end
				end)
			end
			if comecou and os.clock() - ultimo > 1 then som:Pause() end
			for _, t in ipairs(lista) do
				t.Position += UDim2.fromScale(0, dt * vel)
				if t.Position.Y.Scale > 1.02 then vivo = false end
			end
		end
		if not vivo then
			placar.Text = "Fim! Pontos: " .. pontos
			som:Stop()
		end
	end)
end)
end

-- Recordes salvos (aparecem no título de cada jogo)
do
local ARQ = "celular_recordes.txt"
local Http = game:GetService("HttpService")
local recordes = {}
pcall(function()
	if isfile(ARQ) then recordes = Http:JSONDecode(readfile(ARQ)) end
end)
for _, nome in ipairs({"Alvo", "Block Blast", "Magic Tiles", "Subway", "Aviões"}) do
	local titulo, textos = nil, {}
	for _, o in ipairs(telas[nome]:GetChildren()) do
		if o:IsA("TextLabel") then
			if o.Text == nome then titulo = o else table.insert(textos, o) end
		end
	end
	local function mostrarRecorde()
		titulo.Text = nome .. "  🏆 " .. (recordes[nome] or 0)
	end
	for _, o in ipairs(textos) do
		o:GetPropertyChangedSignal("Text"):Connect(function()
			local pontos = tonumber(o.Text:match("Pontos: (%d+)"))
			if pontos and pontos > (recordes[nome] or 0) then
				recordes[nome] = pontos
				mostrarRecorde()
				pcall(writefile, ARQ, Http:JSONEncode(recordes))
			end
		end)
	end
	mostrarRecorde()
end
end

-- Ajustes (tudo fica salvo)
do
local aj = app("Ajustes", "⚙️", Color3.fromRGB(110, 110, 118))
local Http = game:GetService("HttpService")
local ARQ = "celular_ajustes.txt"
local op = {tamanho = 3, pct = 100, cor = 1, sons = true, barra = 1, bola = false, fps = 1}
pcall(function()
	if isfile(ARQ) then
		for k, v in pairs(Http:JSONDecode(readfile(ARQ))) do op[k] = v end
	end
end)
local escala = criar("UIScale", corpo, {})
local cores = {{"Prata", branco}, {"Dourado", Color3.fromRGB(255, 200, 60)},
	{"Azul", azul}, {"Rosa", Color3.fromRGB(255, 100, 180)}}
local bTam, bVol, bCor, bSom, bBarra, bBola
local barra = botao(visor, "", 0.3, 0.965, 0.4, 0.012, branco, function() mostrar("inicio") end)
local UIS = game:GetService("UserInputService")
barra.InputBegan:Connect(function(toque) -- arrastar para cima volta ao início
	if toque.UserInputType ~= Enum.UserInputType.Touch and toque.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
	local y0, fim = toque.Position.Y, nil
	fim = UIS.InputEnded:Connect(function(f)
		if f.UserInputType ~= toque.UserInputType then return end
		fim:Disconnect()
		if y0 - f.Position.Y > 40 then mostrar("inicio") end
	end)
end)
local function aplicar()
	escala.Scale = 0.7 + op.tamanho * 0.1
	som.Volume = op.sons and op.pct / 100 or 0
	sonsLigados = op.sons
	local borda = corpo:FindFirstChildOfClass("UIStroke")
	borda.Color = branco
	borda:FindFirstChildOfClass("UIGradient").Color = op.cor == 1
		and ColorSequence.new(Color3.fromRGB(235, 235, 240), Color3.fromRGB(90, 90, 100))
		or ColorSequence.new(cores[op.cor][2])
	bTam.Text = "Tamanho: " .. op.tamanho .. "/4"
	bVol.Text = "Volume da música: " .. op.pct .. "%"
	bCor.Text = "Borda: " .. cores[op.cor][1]
	bSom.Text = op.sons and "Sons: ligados" or "Sons: desligados"
	bBarra.Text = "Barrinha: " .. op.barra .. "/3"
	barra.Size = UDim2.fromScale(0.25 + op.barra * 0.15, 0.006 + op.barra * 0.008)
	barra.Position = UDim2.fromScale(0.375 - op.barra * 0.075, 0.97 - op.barra * 0.005)
end
local function salvar()
	aplicar()
	pcall(writefile, ARQ, Http:JSONEncode(op))
end
local bFps
local noCelular = texto(visor, "", 0.08, 0.055, 0.84, 0.025)
local naTela = texto(gui, "", 0, 0, 0, 0)
noCelular.ZIndex, noCelular.Visible, naTela.Visible = 30, false, false
naTela.AnchorPoint, naTela.Position, naTela.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 4), UDim2.fromOffset(190, 20)
naTela.TextStrokeTransparency = 0.3
local lugares = {"desligado", "no celular", "na tela"}
local function mostrarFps()
	noCelular.Visible, naTela.Visible = op.fps == 2, op.fps == 3
	bFps.Text = "FPS e ping: " .. lugares[op.fps]
end
local quadros, comeco = 0, os.clock()
local contador = game:GetService("RunService").RenderStepped:Connect(function()
	quadros += 1
	local passou = os.clock() - comeco
	if passou < 1 then return end
	local ping = "?"
	pcall(function()
		ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
	end)
	local t = "FPS " .. math.floor(quadros / passou + 0.5) .. "  |  Ping " .. ping .. " ms"
	noCelular.Text, naTela.Text = t, t
	quadros, comeco = 0, os.clock()
end)
gui.Destroying:Connect(function() contador:Disconnect() end)
local function item(i, acao)
	return botao(aj, "", 0.08, 0.08 + i * 0.102, 0.84, 0.085, cinza, acao)
end
bTam = item(0, function() op.tamanho = op.tamanho % 4 + 1 salvar() end)
bVol = item(1, function() op.pct = (op.pct + 25) % 125 salvar() end)
bCor = item(2, function() op.cor = op.cor % #cores + 1 salvar() end)
bSom = item(3, function() op.sons = not op.sons salvar() end)
bFps = item(5, function() op.fps = op.fps % 3 + 1 salvar() mostrarFps() end)
mostrarFps()
bBarra = item(4, function() op.barra = op.barra % 3 + 1 salvar() end)
-- botões laterais, como no iPhone
local apagada = criar("TextButton", visor, {Text = "", AutoButtonColor = false, Visible = false, ZIndex = 50,
	BackgroundColor3 = preto, Size = UDim2.fromScale(1, 1)})
redondo(apagada, 0.11)
local function lateral(icone, x, y, acao)
	botao(corpo, icone, x, y, 0.1, 0.07, Color3.fromRGB(120, 120, 130), acao)
end
local hud = redondo(texto(visor, "", 0.2, 0.08, 0.6, 0.06), 0.4)
hud.BackgroundColor3, hud.BackgroundTransparency, hud.ZIndex, hud.Visible = preto, 0.2, 40, false
local vez_hud = 0
local function avisar()
	vez_hud += 1
	local minha = vez_hud
	hud.Text = op.sons and ("🔊 " .. op.pct .. "%") or "🔇 Mudo"
	hud.Visible = true
	task.delay(1.5, function() if minha == vez_hud then hud.Visible = false end end)
end
local function volume(d)
	op.sons, op.pct = true, math.clamp(op.pct + d, 0, 100)
	salvar()
	avisar()
end
lateral("🔇", -0.11, 0.13, function() op.sons = not op.sons salvar() avisar() end)
lateral("＋", -0.11, 0.22, function() volume(10) end)
lateral("－", -0.11, 0.31, function() volume(-10) end)
-- tela de bloqueio: papel de parede, relógio e deslizar para cima
local bloqueio = redondo(criar("TextButton", visor, {Text = "", AutoButtonColor = false, Visible = false,
	ZIndex = 45, BackgroundColor3 = Color3.fromRGB(28, 30, 70), Size = UDim2.fromScale(1, 1)}), 0.11)
local imagem = redondo(criar("ImageLabel", bloqueio, {BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Stretch, Size = UDim2.fromScale(1, 1)}), 0.11)
local relogio = texto(bloqueio, "", 0.1, 0.12, 0.8, 0.12)
texto(bloqueio, "▲\nDeslize para cima", 0.1, 0.84, 0.8, 0.1)
local function bloquear()
	for _, o in ipairs(visor:GetChildren()) do
		if o ~= bloqueio and o:IsA("ImageLabel") then imagem.Image = o.Image end -- papel de parede
	end
	relogio.Text = os.date("%H:%M")
	bloqueio.Visible = true
end
bloqueio.InputBegan:Connect(function(toque)
	if toque.UserInputType ~= Enum.UserInputType.Touch and toque.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
	local y0, fim = toque.Position.Y, nil
	fim = UIS.InputEnded:Connect(function(f)
		if f.UserInputType ~= toque.UserInputType then return end
		fim:Disconnect()
		if y0 - f.Position.Y > 40 then bloqueio.Visible = false end
	end)
end)
local function ligarDesligar()
	if apagada.Visible then
		apagada.Visible = false -- ligou: aparece o bloqueio
		bloquear()
	else
		apagada.Visible = true
	end
end
apagada.Activated:Connect(ligarDesligar)
task.defer(bloquear)
corpo:GetPropertyChangedSignal("Visible"):Connect(function()
	if corpo.Visible and bloqueio.Visible then bloquear() end -- atualiza foto e hora
end)
lateral("⏻", 1.02, 0.22, ligarDesligar)
aplicar()
end

-- Silenciar o som do jogo (os sons do celular continuam)
do
local mudo, guardados = false, {}
local function calar(o)
	if not (o:IsA("Sound") and not o:IsDescendantOf(gui)) or guardados[o] then return end
	local dados = {volume = o.Volume}
	guardados[o] = dados
	o.Volume = 0
	-- se o jogo aumentar o volume de novo, zera outra vez
	dados.ligacao = o:GetPropertyChangedSignal("Volume"):Connect(function()
		if o.Volume > 0 then
			dados.volume = o.Volume
			o.Volume = 0
		end
	end)
end
local function devolver()
	for o, dados in pairs(guardados) do
		dados.ligacao:Disconnect()
		o.Volume = dados.volume
	end
	table.clear(guardados)
end
local novos
local chave
chave = botao(telas["Ajustes"], "Som do jogo: ligado", 0.08, 0.692, 0.84, 0.085, cinza, function()
	mudo = not mudo
	chave.Text = mudo and "Som do jogo: mudo" or "Som do jogo: ligado"
	if mudo then
		for _, o in ipairs(game:GetDescendants()) do pcall(calar, o) end
		novos = game.DescendantAdded:Connect(function(o) pcall(calar, o) end)
	else
		if novos then novos:Disconnect() end
		devolver()
	end
end)
gui.Destroying:Connect(function()
	if novos then novos:Disconnect() end
	devolver()
end)
end

-- Notas salvas no aparelho
pcall(function()
	if isfile("celular_notas.txt") then bloco.Text = readfile("celular_notas.txt") end
end)
bloco.FocusLost:Connect(function()
	pcall(writefile, "celular_notas.txt", bloco.Text)
end)

-- Som de vitória
do
local vitoria = criar("Sound", gui, {SoundId = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.6})
for _, o in ipairs(visor:GetDescendants()) do
	if o:IsA("TextLabel") then
		o:GetPropertyChangedSignal("Text"):Connect(function()
			if sonsLigados and o.Text:find("venc") then
				for _, tom in ipairs({1, 1.26, 1.5, 2}) do
					vitoria.PlaybackSpeed = tom
					vitoria:Play()
					task.wait(0.15)
				end
			end
		end)
	end
end
end

-- iPhone 3D na mão (só você vê)
do
local modelo
local function peca(nome, tamanho, cor, material, forma)
	return criar("Part", modelo, {Name = nome, Size = tamanho, Color = cor, Material = material,
		Shape = forma or Enum.PartType.Block, CanCollide = false, CanTouch = false,
		CanQuery = false, Massless = true})
end
local function soldar(base, parte, deslocamento)
	parte.CFrame = base.CFrame * deslocamento
	criar("WeldConstraint", parte, {Part0 = base, Part1 = parte})
end
local function guardar()
	if modelo then modelo:Destroy() modelo = nil end
end
local function pegar()
	guardar()
	local boneco = player.Character
	local mao = boneco and (boneco:FindFirstChild("RightHand") or boneco:FindFirstChild("Right Arm"))
	if not mao then return end
	modelo = criar("Model", workspace, {Name = "iPhone3D"})
	local base = peca("Corpo", Vector3.new(0.8, 1.6, 0.12), Color3.fromRGB(120, 120, 128), Enum.Material.Metal)
	base.CFrame = mao.CFrame * CFrame.new(0, -0.4, -0.45) * CFrame.Angles(math.rad(-70), 0, 0)
	criar("WeldConstraint", base, {Part0 = mao, Part1 = base})
	-- tela acesa e ilha
	soldar(base, peca("Tela", Vector3.new(0.72, 1.5, 0.02), Color3.fromRGB(70, 90, 220), Enum.Material.Neon),
		CFrame.new(0, 0, 0.07))
	soldar(base, peca("Ilha", Vector3.new(0.24, 0.07, 0.02), preto, Enum.Material.SmoothPlastic),
		CFrame.new(0, 0.66, 0.085))
	-- câmeras atrás
	soldar(base, peca("Bloco", Vector3.new(0.4, 0.4, 0.05), cinza, Enum.Material.Glass),
		CFrame.new(-0.17, 0.55, -0.08))
	for _, pos in ipairs({Vector2.new(-0.27, 0.63), Vector2.new(-0.07, 0.55), Vector2.new(-0.27, 0.47)}) do
		soldar(base, peca("Lente", Vector3.new(0.05, 0.16, 0.16), preto, Enum.Material.Glass, Enum.PartType.Cylinder),
			CFrame.new(pos.X, pos.Y, -0.11) * CFrame.Angles(0, math.rad(90), 0))
	end
end
local function conferir()
	if corpo.Visible then pegar() else guardar() end
end
corpo:GetPropertyChangedSignal("Visible"):Connect(conferir)
local renasceu = player.CharacterAdded:Connect(function()
	task.wait(1)
	if gui.Parent then conferir() end
end)
gui.Destroying:Connect(function()
	renasceu:Disconnect()
	guardar()
end)
end

-- FPS até 120 e qualidade mínima enquanto algum modo estiver ligado
local modosAtivos = {}
local function turbo(nome, ligado)
	modosAtivos[nome] = ligado or nil
	local algum = next(modosAtivos) ~= nil
	pcall(function() setfpscap(algum and 120 or 60) end)
	pcall(function()
		settings().Rendering.QualityLevel = algum and Enum.QualityLevel.Level01 or Enum.QualityLevel.Automatic
	end)
end

-- Modo leve: desliga sombras, partículas e rastros (só na sua tela)
do
local leve, mudados, novos = false, {}, nil
local Lighting = game:GetService("Lighting")
local function aliviar(o)
	if o:IsA("Explosion") then o.Visible = false end
	if (o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Smoke") or o:IsA("Fire")
		or o:IsA("Sparkles") or o:IsA("PostEffect")) and o.Enabled then
		mudados[o] = true
		o.Enabled = false
	end
end
local sombras = Lighting.GlobalShadows
local function voltar()
	if novos then
		for _, c in ipairs(novos) do c:Disconnect() end
		novos = nil
		Lighting.GlobalShadows = sombras
	end
	for o in pairs(mudados) do pcall(function() o.Enabled = true end) end
	table.clear(mudados)
end
local chave
chave = botao(telas["Ajustes"], "Modo leve: desligado", 0.08, 0.794, 0.84, 0.085, cinza, function()
	leve = not leve
	turbo("leve", leve)
	chave.BackgroundColor3 = leve and verde or cinza
	chave.Text = leve and "Modo leve: ligado" or "Modo leve: desligado"
	if not leve then voltar() return end
	sombras = Lighting.GlobalShadows
	Lighting.GlobalShadows = false
	local function novo(o) pcall(aliviar, o) end
	novos = {workspace.DescendantAdded:Connect(novo), Lighting.DescendantAdded:Connect(novo)}
	task.spawn(function()
		for _, raiz in ipairs({workspace, Lighting}) do
			for i, o in ipairs(raiz:GetDescendants()) do
				if not leve then return end
				novo(o)
				if i % 500 == 0 then task.wait() end -- aos poucos, para não travar
			end
		end
	end)
end)
gui.Destroying:Connect(voltar)
end


-- Aplicativos em 3D: ícones em bloco e botões com volume
do
for _, nomeTela in ipairs({"inicio", "Jogos"}) do
	for _, b in ipairs(telas[nomeTela]:GetChildren()) do
		if b:IsA("TextButton") and b.Text ~= "‹" then
			b.BackgroundTransparency, b.TextTransparency = 1, 1
			local vp = criar("ViewportFrame", b, {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
				Ambient = Color3.fromRGB(140, 140, 140), LightColor = branco, LightDirection = Vector3.new(-1, -1, -1)})
			local camera = criar("Camera", vp, {FieldOfView = 20,
				CFrame = CFrame.lookAt(Vector3.new(0, 0, 11.3), Vector3.zero)})
			vp.CurrentCamera = camera
			criar("Part", vp, {Anchored = true, Size = Vector3.new(3, 3, 1), Color = b.BackgroundColor3,
				Material = Enum.Material.SmoothPlastic, CFrame = CFrame.Angles(0.3, -0.35, 0)})
			criar("TextLabel", b, {Text = b.Text, TextScaled = true, BackgroundTransparency = 1, ZIndex = 2,
				Position = UDim2.fromScale(0.17, 0.15), Size = UDim2.fromScale(0.6, 0.65)})
		end
	end
end
local semMudar = {["Música"] = true, salvas = true, pesquisa = true, inicio = true, Jogos = true, Xadrez = true, Velha = true, Alvo = true,
	["Block Blast"] = true, ["Magic Tiles"] = true}
for nomeTela, t in pairs(telas) do
	if not semMudar[nomeTela] then
		for _, b in ipairs(t:GetDescendants()) do
			if b:IsA("TextButton") and b.BackgroundTransparency ~= 1 then
				redondo(criar("Frame", b, {BackgroundColor3 = preto, BackgroundTransparency = 0.6,
					BorderSizePixel = 0, Position = UDim2.fromScale(0, 0.84), Size = UDim2.fromScale(1, 0.16)}), 0.5)
			end
		end
	end
end
end

-- Modo ultra: gráficos simples para ganhar FPS
do
local ultra, originais = false, {}
local function mudar(o, prop, valor)
	local antes = o[prop]
	if antes == valor then return end
	originais[o] = originais[o] or {}
	if originais[o][prop] == nil then originais[o][prop] = antes end
	o[prop] = valor
end
local function simples(o)
	if o:IsA("Clouds") then mudar(o, "Enabled", false) end
	if o:IsA("Atmosphere") then
		mudar(o, "Density", 0)
		mudar(o, "Haze", 0)
		mudar(o, "Glare", 0)
	end
	if o:IsA("Explosion") then o.Visible = false end
	if o:IsA("BasePart") then
		mudar(o, "Material", Enum.Material.SmoothPlastic)
		mudar(o, "Reflectance", 0)
		mudar(o, "CastShadow", false)
		if o:IsA("MeshPart") then mudar(o, "TextureID", "") end
	elseif o:IsA("Decal") or o:IsA("Texture") then
		mudar(o, "Transparency", 1)
	elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Smoke")
		or o:IsA("Fire") or o:IsA("Sparkles") or o:IsA("PostEffect") then
		mudar(o, "Enabled", false)
	end
end
local novos
local b
b = botao(telas["Ajustes"], "Modo ultra: desligado", 0.08, 0.896, 0.84, 0.085, cinza, function()
	ultra = not ultra
	turbo("ultra", ultra)
	b.Text = ultra and "Modo ultra: ligado" or "Modo ultra: desligado"
	b.BackgroundColor3 = ultra and verde or cinza
	if ultra then
		local luz = game:GetService("Lighting")
		pcall(mudar, luz, "GlobalShadows", false)
		for _, o in ipairs(luz:GetDescendants()) do pcall(simples, o) end
		pcall(mudar, workspace.Terrain, "WaterWaveSize", 0)
		pcall(mudar, workspace.Terrain, "WaterReflectance", 0)
		novos = workspace.DescendantAdded:Connect(function(o) pcall(simples, o) end)
		for i, o in ipairs(workspace:GetDescendants()) do
			if not ultra then return end
			pcall(simples, o)
			if i % 500 == 0 then task.wait() end
		end
	else
		if novos then novos:Disconnect() end
		for o, props in pairs(originais) do
			for prop, v in pairs(props) do pcall(function() o[prop] = v end) end
		end
		table.clear(originais)
	end
end)
end

-- Salvar botões de modo, posição do celular e tela aberta
do
local function botaoDe(telaNome, inicioTexto)
	for _, o in ipairs(telas[telaNome]:GetChildren()) do
		if o:IsA("TextButton") and acoes[o] then
			for _, t in ipairs(inicioTexto) do
				if o.Text:find(t, 1, true) == 1 then return o end
			end
		end
	end
end
local modos = {"IA ", "2 jogadores"}
for chave, info in pairs({leve = {"Ajustes", {"Modo leve"}}, ultra = {"Ajustes", {"Modo ultra"}},
	mudo = {"Ajustes", {"Som do jogo"}}, mxad = {"Xadrez", modos}, mduelo = {"Duelo", modos},
	malvo = {"Alvo", {"Fácil", "Médio", "Difícil"}}}) do
	local b = botaoDe(info[1], info[2])
	if b then
		lembrar(chave, function() return b.Text end, function(v)
			for _ = 1, 3 do
				if b.Text == v then break end
				acoes[b]()
			end
		end)
	end
end
lembrar("janela", function()
	local q = corpo.Position
	local aberta = "inicio"
	for n, t in pairs(telas) do if t.Visible then aberta = n end end
	return {q.X.Scale, q.X.Offset, q.Y.Scale, q.Y.Offset, corpo.Visible, aberta}
end, function(v)
	corpo.Position = UDim2.new(v[1], v[2], v[3], v[4])
	corpo.Visible = v[5]
	mostrar(telas[v[6]] and v[6] or "inicio")
end)
end

-- Arrastar: "area" é onde o dedo pega, "alvo" é o que se move
local UIS = game:GetService("UserInputService")
local arrastou = false
local function arrastavel(area, alvo)
	area.Active = true
	area.InputBegan:Connect(function(toque)
		if toque.UserInputType ~= Enum.UserInputType.MouseButton1
			and toque.UserInputType ~= Enum.UserInputType.Touch then return end
		local inicioToque, posInicial = toque.Position, alvo.Position
		arrastou = false
		local mover, soltar
		mover = UIS.InputChanged:Connect(function(m)
			if m ~= toque and m.UserInputType ~= Enum.UserInputType.MouseMovement then return end
			local d = m.Position - inicioToque
			if d.Magnitude > 8 then arrastou = true end
			if arrastou then
				alvo.Position = UDim2.new(posInicial.X.Scale, posInicial.X.Offset + d.X,
					posInicial.Y.Scale, posInicial.Y.Offset + d.Y)
			end
		end)
		soltar = UIS.InputEnded:Connect(function(f)
			if f == toque or f.UserInputType == Enum.UserInputType.MouseButton1 then
				mover:Disconnect()
				soltar:Disconnect()
			end
		end)
	end)
end
local alca = criar("Frame", visor, {BackgroundTransparency = 1, ZIndex = 5,
	Size = UDim2.fromScale(1, 0.065)})
corpo.Active, corpo.Draggable = true, true -- borda ou espaço vazio
arrastavel(abrir, abrir)

abrir.Activated:Connect(function()
	if arrastou then arrastou = false return end
	corpo.Visible = not corpo.Visible
	mostrar("inicio")
end)
task.spawn(function()
	while gui.Parent do
		hora.Text = os.date("%H:%M")
		task.wait(5)
	end
end)
