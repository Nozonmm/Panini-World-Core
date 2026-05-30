-- src/ServerScriptService/CoreServidor/AdministradorDatos.lua

local Players = game:GetService("Players")

-- Referenciamos el módulo de ProfileService que acabamos de guardar
local ProfileService = require(script.Parent.ProfileService)

-- 1. LA PLANTILLA MAESTRA (Lo que recibe un jugador nuevo en el minuto 1)
local PlantillaDatos = {
	Coins = 0,
	Gems = 0,
	Energia = 20, -- Según tu GDD, empezamos con un límite de energía
	Album = {},   -- Una tabla vacía donde luego guardaremos los IDs de los stickers
	SobresAbiertos = 0, -- Para calcular el "Pity System" más adelante
	LoginStreak = 0 -- Para el sistema de retención
}

-- 2. CREAMOS LA BASE DE DATOS PRINCIPAL
local PerfilStore = ProfileService.GetProfileStore(
	"PaniniWorld_Datos_v1", -- Si alguna vez quieres resetear el juego entero, solo cambias este nombre a v2
	PlantillaDatos
)

-- 3. MEMORIA CACHÉ DEL SERVIDOR
-- Aquí guardaremos la información de los jugadores que están actualmente jugando
local PerfilesActivos = {}

-- 4. LÓGICA CUANDO ALGUIEN ENTRA AL JUEGO
local function AlEntrarJugador(jugador)
	-- Intentamos cargar los datos del jugador desde los servidores de Roblox
	local perfil = PerfilStore:LoadProfileAsync("Jugador_" .. jugador.UserId)
	
	if perfil ~= nil then
		perfil:AddUserId(jugador.UserId) -- Cumple con políticas de privacidad de Roblox
		perfil:Reconcile() -- Magia pura: si en el futuro agregas "Fama" a la plantilla, esto se lo añade a los jugadores viejos sin borrar sus datos
		
		-- Si el jugador entra a otro servidor mientras se está guardando en este, lo expulsamos por seguridad (evita clonar ítems)
		perfil:ListenToRelease(function()
			PerfilesActivos[jugador] = nil
			jugador:Kick("Tus datos se están cargando en otro servidor. Por favor, vuelve a entrar.")
		end)
		
		-- Verificamos si el jugador sigue en el juego (quizás se desconectó mientras cargaba)
		if jugador:IsDescendantOf(Players) == true then
			PerfilesActivos[jugador] = perfil
			print("✅ Datos cargados exitosamente para: " .. jugador.Name)
			-- ¡Aquí es donde luego conectaremos tu Interfaz Gráfica (UI) para que muestre las monedas!
		else
			perfil:Release()
		end
	else
		-- Si los servidores de Roblox fallan (pasa a veces), es mejor expulsar al jugador para que no pierda su progreso.
		jugador:Kick("No pudimos cargar tus datos de Panini World. Inténtalo de nuevo.") 
	end
end

-- 5. LÓGICA CUANDO ALGUIEN SALE DEL JUEGO
local function AlSalirJugador(jugador)
	local perfil = PerfilesActivos[jugador]
	if perfil ~= nil then
		perfil:Release() -- Guarda de forma segura y libera el bloqueo de datos
	end
end

-- Conectamos las funciones a los eventos nativos de Roblox
Players.PlayerAdded:Connect(AlEntrarJugador)
Players.PlayerRemoving:Connect(AlSalirJugador)

-- Devolvemos la tabla de perfiles por si otros scripts necesitan leer cuánto dinero tiene un jugador
return PerfilesActivos


