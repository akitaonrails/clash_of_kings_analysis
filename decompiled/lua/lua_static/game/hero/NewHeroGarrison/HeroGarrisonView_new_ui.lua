----------------------------
-- Author: Elex
-- Date: 2017-08-25 15:54:08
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
local HeroGarrisonView_new_ui = class("HeroGarrisonView_new_ui")

--#ui propertys


--#function
function HeroGarrisonView_new_ui:create(owner, viewType)
	local ret = HeroGarrisonView_new_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("HeroGarrisonView_new.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function HeroGarrisonView_new_ui:initLang()
end

function HeroGarrisonView_new_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroGarrisonView_new_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroGarrisonView_new_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function HeroGarrisonView_new_ui:initTableView()
	TableViewSmoker:createView(self, "m_listNode", "game.hero.NewHeroGarrison.HeroGarrisonCell_new", 1, 5, "HeroGarrisonCell_new")
end

function HeroGarrisonView_new_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroGarrisonView_new_ui

