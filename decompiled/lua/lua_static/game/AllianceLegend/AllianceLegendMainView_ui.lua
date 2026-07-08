----------------------------
-- Author: Elex
-- Date: 2019-01-23 Wednesday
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
local AllianceLegendMainView_ui = class("AllianceLegendMainView_ui")

--#ui propertys


--#function
function AllianceLegendMainView_ui:create(owner, viewType, paramTable)
	local ret = AllianceLegendMainView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("AllianceLegendMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceLegendMainView_ui:initLang()
	LabelSmoker:setText(self.m_nameTxt1, "160655")
	LabelSmoker:setText(self.m_nameTxt2, "160684")
	LabelSmoker:setText(self.m_titleTxt, "160636")
	ButtonSmoker:setText(self.m_curRequestBtn, "102271")
end

function AllianceLegendMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceLegendMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceLegendMainView_ui:onRankButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankButtonClick", pSender, event)
end

function AllianceLegendMainView_ui:onMemberButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMemberButtonClick", pSender, event)
end

function AllianceLegendMainView_ui:onRewardBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardBtnClick", pSender, event)
end

function AllianceLegendMainView_ui:onCurRequestBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCurRequestBtnClick", pSender, event)
end

function AllianceLegendMainView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AllianceLegendMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_questList", "game.AllianceLegend.AllianceLegendCell", 1, 5, "AllianceLegendCell")
end

function AllianceLegendMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceLegendMainView_ui

