----------------------------
-- Author: Elex
-- Date: 2020-06-01 Monday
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
local FTRewardView_ui = class("FTRewardView_ui")

--#ui propertys


--#function
function FTRewardView_ui:create(owner, viewType, paramTable)
	local ret = FTRewardView_ui.new()
	CustomUtility:LoadUi("FTRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FTRewardView_ui:initLang()
	LabelSmoker:setText(self.m_nameLabel, "119054")
	ButtonSmoker:setText(self.m_okBtn, "confirm")
end

function FTRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTRewardView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function FTRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbGoods", "game.formationTrain.common.FTRewardCell", 1, 5, "FTRewardCell")
end

function FTRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FTRewardView_ui

