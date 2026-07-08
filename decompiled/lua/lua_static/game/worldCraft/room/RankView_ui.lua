----------------------------
-- Author: Elex
-- Date: 2020-09-25 Friday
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
local RankView_ui = class("RankView_ui")

--#ui propertys


--#function
function RankView_ui:create(owner, viewType, paramTable)
	local ret = RankView_ui.new()
	CustomUtility:LoadUi("WorldCraftRoomRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RankView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "45000316")
	ButtonSmoker:setText(self.m_pageBtn1, "41576277")
	ButtonSmoker:setText(self.m_pageBtn2, "41576278")
end

function RankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RankView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function RankView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function RankView_ui:onClickPage1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage1", pSender, event)
end

function RankView_ui:onClickPage2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage2", pSender, event)
end

return RankView_ui

