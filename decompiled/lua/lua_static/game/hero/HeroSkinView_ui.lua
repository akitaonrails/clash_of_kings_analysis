----------------------------
-- Author: Elex
-- Date: 2019-01-14 Monday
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
local HeroSkinView_ui = class("HeroSkinView_ui")

--#ui propertys


--#function
function HeroSkinView_ui:create(owner, viewType, paramTable)
	local ret = HeroSkinView_ui.new()
	CustomUtility:LoadUi("HeroSkinView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroSkinView_ui:initLang()
end

function HeroSkinView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroSkinView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroSkinView_ui:onHeroSkinSkillClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHeroSkinSkillClick", pSender, event)
end

function HeroSkinView_ui:onSkinBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkinBtnClick", pSender, event)
end

function HeroSkinView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.hero.HeroSkinCell", 1, 4, "HeroSkinCell")
end

function HeroSkinView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroSkinView_ui

