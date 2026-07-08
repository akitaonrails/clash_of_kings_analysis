----------------------------
-- Author: Elex
-- Date: 2020-01-10 Friday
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
local AllianceActiveAllRankView_ui = class("AllianceActiveAllRankView_ui")

--#ui propertys


--#function
function AllianceActiveAllRankView_ui:create(owner, viewType, paramTable)
	local ret = AllianceActiveAllRankView_ui.new()
	CustomUtility:LoadUi("AllianceActiveAllRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceActiveAllRankView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "623985")
end

function AllianceActiveAllRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceActiveAllRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceActiveAllRankView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AllianceActiveAllRankView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AllianceActiveAllRankView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AllianceActiveAllRankView_ui:onRewardBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardBtnClick", pSender, event)
end

function AllianceActiveAllRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.AllianceActive.AllianceActiveAllRankCell", 1, 5, "AllianceActiveAllRankCell")
end

function AllianceActiveAllRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceActiveAllRankView_ui

