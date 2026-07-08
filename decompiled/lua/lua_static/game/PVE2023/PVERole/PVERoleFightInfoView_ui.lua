----------------------------
-- Author: Elex
-- Date: 2023-10-17 Tuesday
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
local PVERoleFightInfoView_ui = class("PVERoleFightInfoView_ui")

--#ui propertys


--#function
function PVERoleFightInfoView_ui:create(owner, viewType, paramTable)
	local ret = PVERoleFightInfoView_ui.new()
	CustomUtility:LoadUi("PVERoleFightInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function PVERoleFightInfoView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "682475")
end

function PVERoleFightInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVERoleFightInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVERoleFightInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function PVERoleFightInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.PVE2023.PVERole.PVERoleFightInfoCell", 1, 20, "PVERoleFightInfoCell")
end

function PVERoleFightInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PVERoleFightInfoView_ui

