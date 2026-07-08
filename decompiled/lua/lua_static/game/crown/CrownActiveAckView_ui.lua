----------------------------
-- Author: Elex
-- Date: 2018-12-29 Saturday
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
local CrownActiveAckView_ui = class("CrownActiveAckView_ui")

--#ui propertys


--#function
function CrownActiveAckView_ui:create(owner, viewType, paramTable)
	local ret = CrownActiveAckView_ui.new()
	CustomUtility:LoadUi("CrownActiveAckView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CrownActiveAckView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "5600226")
	LabelSmoker:setText(self.m_title2Label, "5600231")
	LabelSmoker:setText(self.m_title2Label2, "5600168")
	ButtonSmoker:setText(self.m_btnOK, "5600265")
end

function CrownActiveAckView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownActiveAckView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CrownActiveAckView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function CrownActiveAckView_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

function CrownActiveAckView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.crown.CrownActiveAckCell", 1, 5, "CrownActiveAckCell")
end

function CrownActiveAckView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CrownActiveAckView_ui

