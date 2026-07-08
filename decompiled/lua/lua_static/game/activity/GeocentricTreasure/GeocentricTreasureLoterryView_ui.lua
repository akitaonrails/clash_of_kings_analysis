----------------------------
-- Author: Elex
-- Date: 2020-11-12 Thursday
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
local GeocentricTreasureLoterryView_ui = class("GeocentricTreasureLoterryView_ui")

--#ui propertys


--#function
function GeocentricTreasureLoterryView_ui:create(owner, viewType, paramTable)
	local ret = GeocentricTreasureLoterryView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GeocentricTreasureLoterryView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GeocentricTreasureLoterryView_ui:initLang()
	LabelSmoker:setText(self.m_btnLvUpLabel, "9461199")
	ButtonSmoker:setText(self.m_OpenLvUp, "4200154")
	ButtonSmoker:setText(self.m_HoeMaxButton, "121987")
end

function GeocentricTreasureLoterryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GeocentricTreasureLoterryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GeocentricTreasureLoterryView_ui:onClickRewardPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardPreview", pSender, event)
end

function GeocentricTreasureLoterryView_ui:onBtnOpenLvUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnOpenLvUp", pSender, event)
end

function GeocentricTreasureLoterryView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function GeocentricTreasureLoterryView_ui:onLotteryBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLotteryBtn1", pSender, event)
end

function GeocentricTreasureLoterryView_ui:onLotteryBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLotteryBtn2", pSender, event)
end

function GeocentricTreasureLoterryView_ui:onControlButton28(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton28", pSender, event)
end

function GeocentricTreasureLoterryView_ui:onBtnLvUpClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLvUpClose", pSender, event)
end

function GeocentricTreasureLoterryView_ui:onHoeLvUpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHoeLvUpClick", pSender, event)
end

function GeocentricTreasureLoterryView_ui:onHoeMaxClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHoeMaxClick", pSender, event)
end

function GeocentricTreasureLoterryView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return GeocentricTreasureLoterryView_ui

