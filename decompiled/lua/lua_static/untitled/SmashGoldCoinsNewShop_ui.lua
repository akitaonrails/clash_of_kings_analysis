----------------------------
-- Author: Elex
-- Date: 2025-08-18 Monday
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
local SmashGoldCoinsNewShop_ui = class("SmashGoldCoinsNewShop_ui")

--#ui propertys


--#function
function SmashGoldCoinsNewShop_ui:create(owner, viewType, paramTable)
	local ret = SmashGoldCoinsNewShop_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SmashGoldCoinsNewShop.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SmashGoldCoinsNewShop_ui:initLang()
end

function SmashGoldCoinsNewShop_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SmashGoldCoinsNewShop_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SmashGoldCoinsNewShop_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function SmashGoldCoinsNewShop_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function SmashGoldCoinsNewShop_ui:onGoMainView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoMainView", pSender, event)
end

return SmashGoldCoinsNewShop_ui

