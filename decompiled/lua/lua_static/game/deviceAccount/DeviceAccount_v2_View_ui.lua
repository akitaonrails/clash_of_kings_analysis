----------------------------
-- Author: Elex
-- Date: 2020-02-24 Monday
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
local DeviceAccount_v2_View_ui = class("DeviceAccount_v2_View_ui")

--#ui propertys


--#function
function DeviceAccount_v2_View_ui:create(owner, viewType, paramTable)
	local ret = DeviceAccount_v2_View_ui.new()
	CustomUtility:LoadUi("DeviceAccount_v2_View.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DeviceAccount_v2_View_ui:initLang()
	ButtonSmoker:setText(self.m_startNewGame, "105263")
end

function DeviceAccount_v2_View_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DeviceAccount_v2_View_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DeviceAccount_v2_View_ui:onClickNormalBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNormalBtn", pSender, event)
end

function DeviceAccount_v2_View_ui:onClickGreenBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGreenBtn", pSender, event)
end

function DeviceAccount_v2_View_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function DeviceAccount_v2_View_ui:onClickNewGame(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNewGame", pSender, event)
end

function DeviceAccount_v2_View_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView1", "game.deviceAccount.DeviceAccount_v2_Cell", 1, 6, "DeviceAccount_v2_Cell")
end

function DeviceAccount_v2_View_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DeviceAccount_v2_View_ui

