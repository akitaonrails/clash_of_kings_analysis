----------------------------
-- Author: Elex
-- Date: 2023-06-07 Wednesday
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
local BackServerBPView_ui = class("BackServerBPView_ui")

--#ui propertys


--#function
function BackServerBPView_ui:create(owner, viewType, paramTable)
	local ret = BackServerBPView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BackServerBPView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BackServerBPView_ui:initLang()
	LabelSmoker:setText(self.m_lblTime, "623057")
	LabelSmoker:setText(self.m_lblbuff, "104953")
	ButtonSmoker:setText(self.m_btnAllRwd, "164205")
end

function BackServerBPView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BackServerBPView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BackServerBPView_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function BackServerBPView_ui:onClickBuffInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuffInfo", pSender, event)
end

function BackServerBPView_ui:onClickAllReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllReward", pSender, event)
end

function BackServerBPView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.Blessing.AncestorsBlessingCell", 1, 0, "AncestorsBlessingCell")
end

function BackServerBPView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BackServerBPView_ui

