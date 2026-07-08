----------------------------
-- Author: Elex
-- Date: 2018-11-19 Monday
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
local CrownUnlockView_ui = class("CrownUnlockView_ui")

--#ui propertys


--#function
function CrownUnlockView_ui:create(owner, viewType, paramTable)
	local ret = CrownUnlockView_ui.new()
	CustomUtility:LoadUi("CrownUnlockView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CrownUnlockView_ui:initLang()
	LabelSmoker:setText(self.m_msg2Label, "5600254")
	ButtonSmoker:setText(self.m_unlockBtn, "5600251")
end

function CrownUnlockView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownUnlockView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CrownUnlockView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function CrownUnlockView_ui:onUnlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUnlockClick", pSender, event)
end

function CrownUnlockView_ui:initTableView()
	TableViewSmoker:createView(self, "m_conTableView", "game.crown.CrownUnlockCell", 1, 3, "CrownUnlockCell")
end

function CrownUnlockView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CrownUnlockView_ui

