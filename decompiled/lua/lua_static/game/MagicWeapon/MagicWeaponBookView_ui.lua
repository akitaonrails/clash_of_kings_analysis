----------------------------
-- Author: Elex
-- Date: 2026-05-06 Wednesday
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
local MagicWeaponBookView_ui = class("MagicWeaponBookView_ui")

--#ui propertys


--#function
function MagicWeaponBookView_ui:create(owner, viewType, paramTable)
	local ret = MagicWeaponBookView_ui.new()
	CustomUtility:LoadUi("MagicWeaponBookView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MagicWeaponBookView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "53110421")
end

function MagicWeaponBookView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicWeaponBookView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicWeaponBookView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function MagicWeaponBookView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.MagicWeapon.MagicWeaponBookListCell", 1, 2, "MagicWeaponBookListCell")
end

function MagicWeaponBookView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MagicWeaponBookView_ui

