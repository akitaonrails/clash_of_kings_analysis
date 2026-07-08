----------------------------
-- Author: Elex
-- Date: 2019-06-27 Thursday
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
local OldPlayerGiftView_ui = class("OldPlayerGiftView_ui")

--#ui propertys


--#function
function OldPlayerGiftView_ui:create(owner, viewType, paramTable)
	local ret = OldPlayerGiftView_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("OldPlayerGiftView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function OldPlayerGiftView_ui:initLang()
	LabelSmoker:setText(self.m_shareTimeLabel, "610008")
	LabelSmoker:setText(self.m_lb1, "139381")
	LabelSmoker:setText(self.m_lbMoney, "139381")
end

function OldPlayerGiftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OldPlayerGiftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OldPlayerGiftView_ui:onClickBtnGetRewad(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGetRewad", pSender, event)
end

function OldPlayerGiftView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function OldPlayerGiftView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return OldPlayerGiftView_ui

