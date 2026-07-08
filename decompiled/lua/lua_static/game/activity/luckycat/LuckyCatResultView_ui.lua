----------------------------
-- Author: Elex
-- Date: 2025-06-26 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local LuckyCatResultView_ui = class("LuckyCatResultView_ui")

--#ui propertys


--#function
function LuckyCatResultView_ui:create(owner, viewType, paramTable)
	local ret = LuckyCatResultView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("LuckyCatResultView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LuckyCatResultView_ui:initLang()
end

function LuckyCatResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LuckyCatResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LuckyCatResultView_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function LuckyCatResultView_ui:onAgainClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAgainClick", pSender, event)
end

function LuckyCatResultView_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

return LuckyCatResultView_ui

