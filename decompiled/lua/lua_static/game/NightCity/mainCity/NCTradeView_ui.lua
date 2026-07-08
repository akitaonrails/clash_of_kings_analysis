----------------------------
-- Author: Elex
-- Date: 2025-03-21 Friday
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
local NCTradeView_ui = class("NCTradeView_ui")

--#ui propertys


--#function
function NCTradeView_ui:create(owner, viewType, paramTable)
	local ret = NCTradeView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NCTradeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCTradeView_ui:initLang()
	ButtonSmoker:setText(self.m_btnOneReward, "52247734")
	ButtonSmoker:setText(self.m_btnOneSend, "52247733")
end

function NCTradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCTradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCTradeView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function NCTradeView_ui:onClickSend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSend", pSender, event)
end

return NCTradeView_ui

