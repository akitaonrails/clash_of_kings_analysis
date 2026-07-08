----------------------------
-- Author: Elex
-- Date: 2025-05-27 Tuesday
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
local Anniversary11MainView_ui = class("Anniversary11MainView_ui")

--#ui propertys


--#function
function Anniversary11MainView_ui:create(owner, viewType, paramTable)
	local ret = Anniversary11MainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("Anniversary11MainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function Anniversary11MainView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9201334")
end

function Anniversary11MainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary11MainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Anniversary11MainView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function Anniversary11MainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_headTableView", "game.anniversary11.Anniversary11MainCell", 0, 8, "Anniversary11MainCell")
end

function Anniversary11MainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return Anniversary11MainView_ui

