----------------------------
-- Author: Elex
-- Date: 2023-05-30 Tuesday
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
local BackServerGiftView_ui = class("BackServerGiftView_ui")

--#ui propertys


--#function
function BackServerGiftView_ui:create(owner, viewType, paramTable)
	local ret = BackServerGiftView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("BackServerGiftView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BackServerGiftView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF9, "360608")
	MarqueeSmoker:setText(self.m_lbTitle, "360607")
end

function BackServerGiftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BackServerGiftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BackServerGiftView_ui:onGetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetClick", pSender, event)
end

function BackServerGiftView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function BackServerGiftView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function BackServerGiftView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BackServerGiftView_ui

