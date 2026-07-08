----------------------------
-- Author: Elex
-- Date: 2020-09-28 Monday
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
local MessageCenterView_ui = class("MessageCenterView_ui")

--#ui propertys


--#function
function MessageCenterView_ui:create(owner, viewType, paramTable)
	local ret = MessageCenterView_ui.new()
	CustomUtility:LoadUi("MessageCenterView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MessageCenterView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52034802")
	LabelSmoker:setText(self.m_showlabel, "52034803")
end

function MessageCenterView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MessageCenterView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MessageCenterView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function MessageCenterView_ui:onClickHideButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHideButton", pSender, event)
end

function MessageCenterView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.MessageCenter.MessageCenterButtonCell", 0, 5, "MessageCenterButtonCell")
end

function MessageCenterView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MessageCenterView_ui

