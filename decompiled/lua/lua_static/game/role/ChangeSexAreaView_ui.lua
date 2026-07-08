----------------------------
-- Author: Elex
-- Date: 2020-01-19 Sunday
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
local ChangeSexAreaView_ui = class("ChangeSexAreaView_ui")

--#ui propertys


--#function
function ChangeSexAreaView_ui:create(owner, viewType, paramTable)
	local ret = ChangeSexAreaView_ui.new()
	CustomUtility:LoadUi("ChangeSexAreaView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ChangeSexAreaView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "350405")
	LabelSmoker:setText(self.m_pSettingTitle, "670017")
	LabelSmoker:setText(self.m_pPlaceTitle, "670017")
	ButtonSmoker:setText(self.m_confirmBtn, "101274")
end

function ChangeSexAreaView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChangeSexAreaView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChangeSexAreaView_ui:onClickMale(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMale", pSender, event)
end

function ChangeSexAreaView_ui:onClickFemale(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFemale", pSender, event)
end

function ChangeSexAreaView_ui:onConfirmClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmClick", pSender, event)
end

function ChangeSexAreaView_ui:onClickSelectArea(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelectArea", pSender, event)
end

function ChangeSexAreaView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView31", "game.role.SexAreaSettingCell", 1, 2, "SexAreaSettingCell")
	TableViewSmoker:createView(self, "m_pTableViewArea", "game.role.SexAreaAreaCell", 1, 5, "SexArea_AreaCell")
end

function ChangeSexAreaView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChangeSexAreaView_ui

