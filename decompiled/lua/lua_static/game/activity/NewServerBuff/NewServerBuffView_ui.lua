----------------------------
-- Author: Elex
-- Date: 2019-11-01 Friday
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
local NewServerBuffView_ui = class("NewServerBuffView_ui")

--#ui propertys


--#function
function NewServerBuffView_ui:create(owner, viewType, paramTable)
	local ret = NewServerBuffView_ui.new()
	CustomUtility:LoadUi("NewServerBuffView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewServerBuffView_ui:initLang()
end

function NewServerBuffView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewServerBuffView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewServerBuffView_ui:onTipsButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsButtonClick", pSender, event)
end

function NewServerBuffView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.NewServerBuff.NewServerBuffCell", 1, 10, "NewServerBuffCell")
end

function NewServerBuffView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewServerBuffView_ui

