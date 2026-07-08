----------------------------
-- Author: Elex
-- Date: 2025-04-02 Wednesday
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
local SmashGoldCoinsView_ui = class("SmashGoldCoinsView_ui")

--#ui propertys


--#function
function SmashGoldCoinsView_ui:create(owner, viewType, paramTable)
	local ret = SmashGoldCoinsView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SmashGoldCoinsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SmashGoldCoinsView_ui:initLang()
end

function SmashGoldCoinsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SmashGoldCoinsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SmashGoldCoinsView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function SmashGoldCoinsView_ui:onClickLibao(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLibao", pSender, event)
end

function SmashGoldCoinsView_ui:onClickShop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShop", pSender, event)
end

function SmashGoldCoinsView_ui:onClickTenPush(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTenPush", pSender, event)
end

function SmashGoldCoinsView_ui:onClickOnePush(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOnePush", pSender, event)
end

function SmashGoldCoinsView_ui:onBtnSkipAnim(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSkipAnim", pSender, event)
end

return SmashGoldCoinsView_ui

