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
local AllianceLegendMemberRankView_ui = class("AllianceLegendMemberRankView_ui")

--#ui propertys


--#function
function AllianceLegendMemberRankView_ui:create(owner, viewType)
	local ret = AllianceLegendMemberRankView_ui.new()
	CustomUtility:LoadUi("AllianceLegendMemberRankView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function AllianceLegendMemberRankView_ui:initLang()
	LabelSmoker:setText(self.m_rankTitle, "170902")
	LabelSmoker:setText(self.m_textTitle3, "160669")
	LabelSmoker:setText(self.m_textTitle1, "115825")
	LabelSmoker:setText(self.m_textTitle2, "160668")
end

function AllianceLegendMemberRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceLegendMemberRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceLegendMemberRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_infoList", "game.AllianceLegend.AllianceLegendMemberRankCell", 1, 3, "AllianceLegendMemberRankCell")
end

function AllianceLegendMemberRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceLegendMemberRankView_ui

