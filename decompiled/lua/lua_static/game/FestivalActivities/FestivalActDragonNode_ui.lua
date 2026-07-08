----------------------------
-- Author: Elex
-- Date: 2020-12-17 Thursday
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
local FestivalActDragonNode_ui = class("FestivalActDragonNode_ui")

--#ui propertys


--#function
function FestivalActDragonNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActDragonNode_ui.new()
	CustomUtility:LoadUi("FestivalActDragonNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActDragonNode_ui:initLang()
	LabelSmoker:setText(self.m_lbDesc2, "52044923")
	LabelSmoker:setText(self.m_lb1, "682233")
	LabelSmoker:setText(self.m_lbDesc3, "52044932")
	LabelSmoker:setText(self.m_lbNotice, "52044974")
	ButtonSmoker:setText(self.m_btn1, "52044921")
	ButtonSmoker:setText(self.m_btn2, "52044922")
	ButtonSmoker:setText(self.m_btnFind, "106227")
	ButtonSmoker:setText(self.m_btnDonate, "52044930")
end

function FestivalActDragonNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActDragonNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActDragonNode_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function FestivalActDragonNode_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function FestivalActDragonNode_ui:onClickFind(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFind", pSender, event)
end

function FestivalActDragonNode_ui:onClickBtnRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRank", pSender, event)
end

function FestivalActDragonNode_ui:onClickBtnRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRank", pSender, event)
end

function FestivalActDragonNode_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

function FestivalActDragonNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActDragonNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbView", "game.FestivalActivities.FestivalActDragonNoticeCell", 1, 4, "FestivalActDragonNoticeCell")
end

function FestivalActDragonNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActDragonNode_ui

