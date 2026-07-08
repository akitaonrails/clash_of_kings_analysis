----------------------------
-- Author: Elex
-- Date: 2020-12-03 Thursday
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
local AvatarDuoBaoDrawMallView_ui = class("AvatarDuoBaoDrawMallView_ui")

--#ui propertys


--#function
function AvatarDuoBaoDrawMallView_ui:create(owner, viewType, paramTable)
	local ret = AvatarDuoBaoDrawMallView_ui.new()
	CustomUtility:LoadUi("AvatarDuoBaoDrawMallView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AvatarDuoBaoDrawMallView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "176823")
end

function AvatarDuoBaoDrawMallView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AvatarDuoBaoDrawMallView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AvatarDuoBaoDrawMallView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function AvatarDuoBaoDrawMallView_ui:onSwitch1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch1Click", pSender, event)
end

function AvatarDuoBaoDrawMallView_ui:onSwitch2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch2Click", pSender, event)
end

function AvatarDuoBaoDrawMallView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.avatar.AvatarDuoBaoDrawMallCell", 1, 5, "AvatarDuoBaoDrawMallCell")
end

function AvatarDuoBaoDrawMallView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AvatarDuoBaoDrawMallView_ui

