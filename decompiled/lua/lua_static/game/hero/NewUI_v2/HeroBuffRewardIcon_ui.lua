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
local HeroBuffRewardIcon_ui = class("HeroBuffRewardIcon_ui")

--#ui propertys


--#function
function HeroBuffRewardIcon_ui:create(owner, viewType)
	local ret = HeroBuffRewardIcon_ui.new()
	CustomUtility:LoadUi("HeroBuffRewardIcon.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBuffRewardIcon_ui:initLang()
end

function HeroBuffRewardIcon_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBuffRewardIcon_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroBuffRewardIcon_ui

