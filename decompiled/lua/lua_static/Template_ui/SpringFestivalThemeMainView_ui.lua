----------------------------
-- Author: Elex
-- Date: 2022-12-23 Friday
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
local SpringFestivalThemeMainView_ui = class("SpringFestivalThemeMainView_ui")

--#ui propertys


--#function
function SpringFestivalThemeMainView_ui:create(owner, viewType, paramTable)
	local ret = SpringFestivalThemeMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SpringFestivalThemeMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SpringFestivalThemeMainView_ui:initLang()
end

function SpringFestivalThemeMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SpringFestivalThemeMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SpringFestivalThemeMainView_ui:onRedEnvelopes(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRedEnvelopes", pSender, event)
end

return SpringFestivalThemeMainView_ui

