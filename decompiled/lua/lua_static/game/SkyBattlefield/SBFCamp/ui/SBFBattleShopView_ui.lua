----------------------------
-- Author: Elex
-- Date: 2024-07-16 Tuesday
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
local SBFBattleShopView_ui = class("SBFBattleShopView_ui")

--#ui propertys


--#function
function SBFBattleShopView_ui:create(owner, viewType, paramTable)
	local ret = SBFBattleShopView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("SBFBattleShopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFBattleShopView_ui:initLang()
end

function SBFBattleShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFBattleShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFBattleShopView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFBattleShopView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFBattleShopView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

return SBFBattleShopView_ui

