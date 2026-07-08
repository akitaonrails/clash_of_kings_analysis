----------------------------
-- Author: Elex
-- Date: 2024-08-12 Monday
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
local SkyCityBagViewNew_ui = class("SkyCityBagViewNew_ui")

--#ui propertys


--#function
function SkyCityBagViewNew_ui:create(owner, viewType, paramTable)
	local ret = SkyCityBagViewNew_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityBagViewNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityBagViewNew_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "672568")
end

function SkyCityBagViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityBagViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityBagViewNew_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function SkyCityBagViewNew_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

function SkyCityBagViewNew_ui:onShaixuanClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShaixuanClick", pSender, event)
end

function SkyCityBagViewNew_ui:onClickBagSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBagSearch", pSender, event)
end

function SkyCityBagViewNew_ui:onClickBagClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBagClear", pSender, event)
end

function SkyCityBagViewNew_ui:onOrnamentBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOrnamentBtnClick", pSender, event)
end

function SkyCityBagViewNew_ui:onGoodsBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoodsBtnClick", pSender, event)
end

function SkyCityBagViewNew_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function SkyCityBagViewNew_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return SkyCityBagViewNew_ui

