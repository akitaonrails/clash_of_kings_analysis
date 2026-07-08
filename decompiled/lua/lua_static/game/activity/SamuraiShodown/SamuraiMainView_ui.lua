----------------------------
-- Author: Elex
-- Date: 2019-03-06 Wednesday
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
local SamuraiMainView_ui = class("SamuraiMainView_ui")

--#ui propertys


--#function
function SamuraiMainView_ui:create(owner, viewType, paramTable)
	local ret = SamuraiMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SamuraiMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SamuraiMainView_ui:initLang()
end

function SamuraiMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SamuraiMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SamuraiMainView_ui:onTipClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipClickHelp", pSender, event)
end

function SamuraiMainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SamuraiMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.SamuraiShodown.SamuraiMainCell", 0, 4, "SamuraiMainCell")
end

function SamuraiMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SamuraiMainView_ui

