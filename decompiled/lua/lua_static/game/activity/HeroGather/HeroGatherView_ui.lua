----------------------------
-- Author: Elex
-- Date: 2022-04-24 Sunday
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
local HeroGatherView_ui = class("HeroGatherView_ui")

--#ui propertys


--#function
function HeroGatherView_ui:create(owner, viewType, paramTable)
	local ret = HeroGatherView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroGatherView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroGatherView_ui:initLang()
end

function HeroGatherView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroGatherView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroGatherView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function HeroGatherView_ui:onClickHero1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHero1", pSender, event)
end

function HeroGatherView_ui:onClickHero2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHero2", pSender, event)
end

function HeroGatherView_ui:onClickGather(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGather", pSender, event)
end

return HeroGatherView_ui

