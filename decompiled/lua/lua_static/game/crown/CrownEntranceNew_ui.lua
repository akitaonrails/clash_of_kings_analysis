----------------------------
-- Author: Elex
-- Date: 2019-08-30 Friday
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
local CrownEntranceNew_ui = class("CrownEntranceNew_ui")

--#ui propertys


--#function
function CrownEntranceNew_ui:create(owner, viewType, paramTable)
	local ret = CrownEntranceNew_ui.new()
	CustomUtility:LoadUi("CrownEntranceNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CrownEntranceNew_ui:initLang()
end

function CrownEntranceNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownEntranceNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CrownEntranceNew_ui:onLeftBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftBtnClicked", pSender, event)
end

function CrownEntranceNew_ui:onRightBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightBtnClicked", pSender, event)
end

function CrownEntranceNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_crownTableView", "game.crown.CrownSmallCell", 0, 5, "CrownSmallCell")
end

function CrownEntranceNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CrownEntranceNew_ui

