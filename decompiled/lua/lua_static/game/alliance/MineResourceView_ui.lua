----------------------------
-- Author: Elex
-- Date: 2019-04-18 Thursday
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
local MineResourceView_ui = class("MineResourceView_ui")

--#ui propertys


--#function
function MineResourceView_ui:create(owner, viewType, paramTable)
	local ret = MineResourceView_ui.new()
	CustomUtility:LoadUi("MineResourceView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MineResourceView_ui:initLang()
end

function MineResourceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MineResourceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MineResourceView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function MineResourceView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.alliance.MineResourceCell", 1, 5, "MineResourceCell")
end

function MineResourceView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MineResourceView_ui

