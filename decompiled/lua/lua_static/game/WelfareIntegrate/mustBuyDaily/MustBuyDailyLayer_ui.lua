----------------------------
-- Author: Elex
-- Date: 2025-03-31 Monday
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
local MustBuyDailyLayer_ui = class("MustBuyDailyLayer_ui")

--#ui propertys


--#function
function MustBuyDailyLayer_ui:create(owner, viewType, paramTable)
	local ret = MustBuyDailyLayer_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MustBuyDailyLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MustBuyDailyLayer_ui:initLang()
	MarqueeSmoker:setText(self.m_bottomDes1, "9800233")
	MarqueeSmoker:setText(self.m_bottomDes2, "9800234")
end

function MustBuyDailyLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MustBuyDailyLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MustBuyDailyLayer_ui:onBtnCircleLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnCircleLeft", pSender, event)
end

function MustBuyDailyLayer_ui:onBtnCircleRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnCircleRight", pSender, event)
end

function MustBuyDailyLayer_ui:onShowDesBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShowDesBtn", pSender, event)
end

return MustBuyDailyLayer_ui

