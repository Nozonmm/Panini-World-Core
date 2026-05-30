-- src/ServerScriptService/CoreServidor/SistemaSobres.lua

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdministradorDatos = require(script.Parent.AdministradorDatos) -- Conectamos con la caja fuerte
local BaseDeDatosStickers = require(ReplicatedStorage.ModulosCompartidos.BaseDeDatosStickers)

-- Referencia al "cable" que creó tu compañero
local EventoAbrirSobre = ReplicatedStorage.Eventos.PeticionAbrirSobre

-- TABLA DE PROBABILIDADES (Basado en el GDD)
-- Se usa un sistema de "pesos" (Weights) para el RNG
local Probabilidades = {
	{Rareza = "Común", Peso = 70000},       -- 70%
	{Rareza = "Poco común", Peso = 18000},  -- 18%
	{Rareza = "Raro", Peso = 8000},         -- 8%
	{Rareza = "Épico", Peso = 3000},        -- 3%
	{Rareza = "Legendario", Peso = 900},    -- 0.9%
	{Rareza = "Mítico", Peso = 90},         -- 0.09%
	{Rareza = "1 de 1", Peso = 10}          -- 0.01% (Ajustado para matemática base 100k)
}

local PESO_TOTAL = 100000

-- Función para elegir una rareza al azar
local function TirarDadosRNG(sobresAbiertos)
	-- PITY SYSTEM: Garantizar épico cada 30 sobres
	if sobresAbiertos > 0 and sobresAbiertos % 30 == 0 then
		return "Épico" 
	end
	
	local random = math.random(1, PESO_TOTAL)
	local pesoAcumulado = 0
	
	for _, prob in ipairs(Probabilidades) do
		pesoAcumulado = pesoAcumulado + prob.Peso
		if random <= pesoAcumulado then
			return prob.Rareza
		end
	end
	
	return "Común" -- Fallback de seguridad
end

-- Cuando el jugador hace clic en "Abrir Sobre"
EventoAbrirSobre.OnServerEvent:Connect(function(jugador)
	-- 1. Buscamos los datos seguros del jugador
	local perfiles = AdministradorDatos
	local perfilJugador = perfiles[jugador]
	
	if not perfilJugador then return end -- Si sus datos no han cargado, ignoramos
	
	-- 2. Verificamos la economía (Energía)
	if perfilJugador.Data.Energia >= 1 then
		perfilJugador.Data.Energia = perfilJugador.Data.Energia - 1
		perfilJugador.Data.SobresAbiertos = perfilJugador.Data.SobresAbiertos + 1
		
		-- 3. Tiramos los dados y obtenemos la rareza
		local rarezaGanada = TirarDadosRNG(perfilJugador.Data.SobresAbiertos)
		
		-- (En un juego real, aquí buscaríamos en la BaseDeDatosStickers una carta que coincida con esa rareza)
		-- Por ahora, simularemos que ganaste un sticker específico para la prueba:
		local stickerGanado = "STK_001" -- Messi Básico
		if rarezaGanada == "Épico" then stickerGanado = "STK_002" end
		if rarezaGanada == "Mítico" then stickerGanado = "STK_003" end
		
		-- 4. Guardamos el sticker en el álbum del jugador
		table.insert(perfilJugador.Data.Album, stickerGanado)
		
		print(jugador.Name .. " abrió un sobre. Gastó 1 Energía. Ganó rareza: " .. rarezaGanada .. " (" .. stickerGanado .. ")")
		
		-- 5. Le respondemos al cliente para que lance la animación de dopamina (Near-miss, chispas, etc.)
		-- EventoAbrirSobre:FireClient(jugador, stickerGanado, rarezaGanada)
	else
		print(jugador.Name .. " intentó abrir un sobre pero no tiene energía.")
	end
end)

