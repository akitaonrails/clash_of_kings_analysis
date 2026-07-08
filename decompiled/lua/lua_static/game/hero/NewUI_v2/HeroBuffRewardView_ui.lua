----------------------------
-- Author: Elex
-- Date: 2018-05-09 Wednesday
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
local HeroBuffRewardView_ui = class("HeroBuffRewardView_ui")

--#ui propertys


--#function
function HeroBuffRewardView_ui:create(owner, viewType)
	local ret = HeroBuffRewardView_ui.new()
	CustomUtility:LoadUi("HeroBuffRewardView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroBuffRewardView_ui:initLang()
end

function HeroBuffRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBuffRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBuffRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function HeroBuffRewardView_ui:onIntroButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onIntroButtonClick", pSender, event)
end

function HeroBuffRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.hero.NewUI_v2.HeroBuffRewardCell", 1, 20, "HeroBuffRewardCell")
end

function HeroBuffRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroBuffRewardView_ui

