----------------------------
-- Author: Elex
-- Date: 2019-03-28 Thursday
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
local COSKingRewardView_ui = class("COSKingRewardView_ui")

--#ui propertys


--#function
function COSKingRewardView_ui:create(owner, viewType, paramTable)
	local ret = COSKingRewardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("COSKingRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function COSKingRewardView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF9, "170205")
	LabelSmoker:setText(self.m_rewardTitle, "3200051")
	ButtonSmoker:setText(self.m_rewardBtn, "101274")
end

function COSKingRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function COSKingRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function COSKingRewardView_ui:onRewardBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardBtnClick", pSender, event)
end

function COSKingRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardTbl", "game.activity.CallOfSoldiresAct.COSKingRewardCell", 1, 5, "COSKingRewardCell")
end

function COSKingRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return COSKingRewardView_ui

