----------------------------
-- Author: Elex
-- Date: 2026-06-23 Tuesday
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
local StageTaskNAView_ui = class("StageTaskNAView_ui")

--#ui propertys


--#function
function StageTaskNAView_ui:create(owner, viewType, paramTable)
	local ret = StageTaskNAView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("StageTaskNAView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function StageTaskNAView_ui:initLang()
	LabelSmoker:setText(self.m_rankTxt, "52095511")
	LabelSmoker:setText(self.m_sorceDesc, "133105")
	LabelSmoker:setText(self.m_timeTxt, "53119890")
end

function StageTaskNAView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StageTaskNAView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StageTaskNAView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function StageTaskNAView_ui:onClickMethod(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMethod", pSender, event)
end

function StageTaskNAView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function StageTaskNAView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function StageTaskNAView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.anniversary11.StageTaskNA.StageTaskNACell", 1, 4, "StageTaskNACell")
end

function StageTaskNAView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return StageTaskNAView_ui

