----------------------------
-- Author: Elex
-- Date: 2020-08-25 Tuesday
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
local FinalRankView_ui = class("FinalRankView_ui")

--#ui propertys


--#function
function FinalRankView_ui:create(owner, viewType, paramTable)
	local ret = FinalRankView_ui.new()
	CustomUtility:LoadUi("WorldCraftFinalRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FinalRankView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "45000316")
	LabelSmoker:setText(self.m_textTitle2, "623020")
	LabelSmoker:setText(self.m_textTitle1, "45000352")
	ButtonSmoker:setText(self.m_pageBtn1, "45000241")
	ButtonSmoker:setText(self.m_pageBtn2, "45000242")
	ButtonSmoker:setText(self.m_pageBtn3, "45000243")
end

function FinalRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FinalRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FinalRankView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function FinalRankView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function FinalRankView_ui:onClickPage1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage1", pSender, event)
end

function FinalRankView_ui:onClickPage2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage2", pSender, event)
end

function FinalRankView_ui:onClickPage3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage3", pSender, event)
end

function FinalRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.worldCraft.match.FinalRankCell", 1, 5, "WorldCraftFinalRankCell")
end

function FinalRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FinalRankView_ui

