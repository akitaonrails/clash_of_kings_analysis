----------------------------
-- Author: Elex
-- Date: 2019-07-25 Thursday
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
local CrossServerPayInfoView_ui = class("CrossServerPayInfoView_ui")

--#ui propertys


--#function
function CrossServerPayInfoView_ui:create(owner, viewType, paramTable)
	local ret = CrossServerPayInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CrossServerPayInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CrossServerPayInfoView_ui:initLang()
	LabelSmoker:setText(self.m_descLabel, "9461024")
	LabelSmoker:setText(self.m_row1Label, "9461025")
	LabelSmoker:setText(self.m_row2Label, "9461026")
	LabelSmoker:setText(self.m_row3Label, "9461027")
	LabelSmoker:setText(self.m_pLabelTTF161, "9461022")
	LabelSmoker:setText(self.m_pLabelTTF16, "9461023")
end

function CrossServerPayInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrossServerPayInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CrossServerPayInfoView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function CrossServerPayInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTableView", "game.activity.ActivityPage.CrossServerPayInfoCell", 1, 1, "CrossServerPayInfoCell")
end

function CrossServerPayInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CrossServerPayInfoView_ui

