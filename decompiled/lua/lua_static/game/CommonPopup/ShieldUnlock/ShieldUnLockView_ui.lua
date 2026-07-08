----------------------------
-- Author: Elex
-- Date: 2018-07-18 Wednesday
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
local ShieldUnLockView_ui = class("ShieldUnLockView_ui")

--#ui propertys


--#function
function ShieldUnLockView_ui:create(owner, viewType, paramTable)
	local ret = ShieldUnLockView_ui.new()
	CustomUtility:LoadUi("ShieldUnLockView2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ShieldUnLockView_ui:initLang()
	LabelSmoker:setText(self.m_title, "101219")
end

function ShieldUnLockView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ShieldUnLockView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ShieldUnLockView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView1", "game.CommonPopup.ShieldUnlock.ShieldUnlockCellBG", 1, 10, "ShieldUnlockCellBG")
end

function ShieldUnLockView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ShieldUnLockView_ui

