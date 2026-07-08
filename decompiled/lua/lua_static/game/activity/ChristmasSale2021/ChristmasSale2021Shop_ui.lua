----------------------------
-- Author: Elex
-- Date: 2021-12-07 Tuesday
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
local ChristmasSale2021Shop_ui = class("ChristmasSale2021Shop_ui")

--#ui propertys


--#function
function ChristmasSale2021Shop_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSale2021Shop_ui.new()
	CustomUtility:LoadUi("ChristmasSale2021Shop.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ChristmasSale2021Shop_ui:initLang()
end

function ChristmasSale2021Shop_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSale2021Shop_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasSale2021Shop_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbList", "game.activity.ChristmasSale2021.ChristmasSale2021ShopCell", 1, 10, "ChristmasSale2021ShopCell")
end

function ChristmasSale2021Shop_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChristmasSale2021Shop_ui

