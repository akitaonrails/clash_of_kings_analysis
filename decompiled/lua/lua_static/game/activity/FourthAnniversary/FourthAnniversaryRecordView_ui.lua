----------------------------
-- Author: Elex
-- Date: 2018-08-10 Friday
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
local FourthAnniversaryRecordView_ui = class("FourthAnniversaryRecordView_ui")

--#ui propertys


--#function
function FourthAnniversaryRecordView_ui:create(owner, viewType, paramTable)
	local ret = FourthAnniversaryRecordView_ui.new()
	CustomUtility:LoadUi("FourthAnniversaryRecordView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FourthAnniversaryRecordView_ui:initLang()
end

function FourthAnniversaryRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FourthAnniversaryRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FourthAnniversaryRecordView_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

function FourthAnniversaryRecordView_ui:onNavigatorLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNavigatorLeft", pSender, event)
end

function FourthAnniversaryRecordView_ui:onNavigatorRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNavigatorRight", pSender, event)
end

function FourthAnniversaryRecordView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FourthAnniversaryRecordView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.FourthAnniversary.FourthAnniversaryRewardCell", 0, 10, "FourthAnniversaryRewardCell")
end

function FourthAnniversaryRecordView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FourthAnniversaryRecordView_ui

