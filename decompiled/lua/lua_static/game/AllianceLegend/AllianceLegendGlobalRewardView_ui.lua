----------------------------
-- Author: Elex
-- Date: 2018-03-19 Monday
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
local AllianceLegendGlobalRewardView_ui = class("AllianceLegendGlobalRewardView_ui")

--#ui propertys


--#function
function AllianceLegendGlobalRewardView_ui:create(owner, viewType)
	local ret = AllianceLegendGlobalRewardView_ui.new()
	CustomUtility:LoadUi("AllianceLegendGlobalRewardView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function AllianceLegendGlobalRewardView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "160671")
end

function AllianceLegendGlobalRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceLegendGlobalRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceLegendGlobalRewardView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function AllianceLegendGlobalRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView1", "game.AllianceLegend.AllianceLegendGlobalRewardCell", 1, 5, "AllianceLegendGlobalRewardCell")
end

function AllianceLegendGlobalRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceLegendGlobalRewardView_ui

