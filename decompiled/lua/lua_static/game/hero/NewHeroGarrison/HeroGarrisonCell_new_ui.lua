----------------------------
-- Author: Elex
-- Date: 2019-11-29 Friday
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
local HeroGarrisonCell_new_ui = class("HeroGarrisonCell_new_ui")

--#ui propertys


--#function
function HeroGarrisonCell_new_ui:create(owner, viewType, paramTable)
	local ret = HeroGarrisonCell_new_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("HeroGarrisonCell_new.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroGarrisonCell_new_ui:initLang()
end

function HeroGarrisonCell_new_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroGarrisonCell_new_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroGarrisonCell_new_ui:onClickCellMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCellMore", pSender, event)
end

function HeroGarrisonCell_new_ui:onClickCellTitle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCellTitle", pSender, event)
end

function HeroGarrisonCell_new_ui:initTableView()
	TableViewSmoker:createView(self, "m_buffListTableView", "game.hero.NewHeroGarrison.HeroGarrisonEnterLabelCell", 1, 10, "HeroGarrisonEnterLabelCell")
end

function HeroGarrisonCell_new_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroGarrisonCell_new_ui

