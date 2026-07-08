----------------------------
-- Author: Elex
-- Date: 2018-08-29 Wednesday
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
local MagicBagView_ui = class("MagicBagView_ui")

--#ui propertys


--#function
function MagicBagView_ui:create(owner, viewType, paramTable)
	local ret = MagicBagView_ui.new()
	CustomUtility:LoadUi("MagicBagView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MagicBagView_ui:initLang()
end

function MagicBagView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicBagView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicBagView_ui:initTableView()
	TableViewSmoker:createView(self, "m_itemList", "game.magic.bag.MagicBagCell", 1, 3, "MagicBagCell")
end

function MagicBagView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MagicBagView_ui

