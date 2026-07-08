----------------------------
-- Author: Elex
-- Date: 2020-05-20 Wednesday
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
local FestivalActivitiesDiceNodeNew_ui = class("FestivalActivitiesDiceNodeNew_ui")

--#ui propertys


--#function
function FestivalActivitiesDiceNodeNew_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesDiceNodeNew_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("FestivalActivitiesDiceNodeNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesDiceNodeNew_ui:initLang()
	LabelSmoker:setText(self.m_descLabel, "670850")
	LabelSmoker:setText(self.m_lb1, "670849")
	LabelSmoker:setText(self.m_unlockLabel, "670852")
	ButtonSmoker:setText(self.m_gotoBtn, "670857")
end

function FestivalActivitiesDiceNodeNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesDiceNodeNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesDiceNodeNew_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function FestivalActivitiesDiceNodeNew_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

function FestivalActivitiesDiceNodeNew_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function FestivalActivitiesDiceNodeNew_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

function FestivalActivitiesDiceNodeNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.FestivalActivities.TreasureForest.FestivalActivitiesDiceNodeNewCell", 1, 10, "FestivalActivitiesDiceNodeNewCell")
end

function FestivalActivitiesDiceNodeNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesDiceNodeNew_ui

