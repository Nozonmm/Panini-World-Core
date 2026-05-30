local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- 1. BUSCAMOS LA INTERFAZ DEL JUGADOR
local JugadorLocal = Players.LocalPlayer
local PlayerGui = JugadorLocal:WaitForChild("PlayerGui")

-- OJO: Asegúrate de que en Roblox Studio tu interfaz se llame exactamente "ScreenGui_Sobres" 
-- y tu botón "BotonAbrirSobre"
local PantallaSobres = PlayerGui:WaitForChild("ScreenGui_Sobres")
local Boton = PantallaSobres:WaitForChild("BotonAbrirSobres")

-- 2. BUSCAMOS EL CABLE DE COMUNICACIÓN
local Eventos = ReplicatedStorage:WaitForChild("Eventos")
local EventoAbrirSobre = Eventos:WaitForChild("PeticionAbrirSobre")

-- CONFIGURACIÓN DE ANTI-SPAM
local enCooldown = false
local TIEMPO_ESPERA = 1.5 -- Lo que durará la animación visual en el futuro

-- 3. LÓGICA AL HACER CLIC
Boton.MouseButton1Click:Connect(function()
	if enCooldown then return end
	
	enCooldown = true
	Boton.AutoButtonColor = false
	Boton.Text = "Abriendo..."
	
	-- Mandamos la señal al servidor
	EventoAbrirSobre:FireServer()
	
	task.wait(TIEMPO_ESPERA)
	
	enCooldown = false
	Boton.AutoButtonColor = true
	Boton.Text = "Abrir Sobre (1 Energía)"
end)

-- 4. ESCUCHAMOS LA RESPUESTA DEL SERVIDOR
EventoAbrirSobre.OnClientEvent:Connect(function(stickerId, rarezaGanada, datosSticker)
	print("🎉 [CLIENTE] ¡Animación Activada!")
	print("Sticker: " .. tostring(datosSticker.Nombre))
	print("Rareza: " .. tostring(rarezaGanada))
	print("Descripción: " .. tostring(datosSticker.Descripcion))
end)

