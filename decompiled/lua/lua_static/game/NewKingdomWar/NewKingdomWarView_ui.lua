----------------------------
-- Author: Elex
-- Date: 2017-09-20 Wednesday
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
local NewKingdomWarView_ui = class("NewKingdomWarView_ui")

--#ui propertys


--#function
function NewKingdomWarView_ui:create(owner, viewType)
	local ret = NewKingdomWarView_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NewKingdomWarView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function NewKingdomWarView_ui:initLang()
end

function NewKingdomWarView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewKingdomWarView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewKingdomWarView_ui:onTabButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButton1Click", pSender, event)
end

function NewKingdomWarView_ui:onTabButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButton2Click", pSender, event)
end

function NewKingdomWarView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NewKingdomWar.NewKingdomWarCell", 1, 20, "NewKingdomWarCell")
end

function NewKingdomWarView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewKingdomWarView_ui

