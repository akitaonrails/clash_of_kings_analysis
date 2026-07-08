----------------------------
-- Author: Elex
-- Date: 2019-12-12 Thursday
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
local ChristmasWishesPreview_ui = class("ChristmasWishesPreview_ui")

--#ui propertys


--#function
function ChristmasWishesPreview_ui:create(owner, viewType, paramTable)
	local ret = ChristmasWishesPreview_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChristmasWishesPreview.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasWishesPreview_ui:initLang()
	LabelSmoker:setText(self.m_rwdHeadTxt, "9461245")
	LabelSmoker:setText(self.m_headText, "9461244")
	ButtonSmoker:setText(self.m_btnComfirm, "confirm")
end

function ChristmasWishesPreview_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasWishesPreview_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasWishesPreview_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function ChristmasWishesPreview_ui:onShowRateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShowRateBtn", pSender, event)
end

function ChristmasWishesPreview_ui:onComfirmBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onComfirmBtn", pSender, event)
end

return ChristmasWishesPreview_ui

