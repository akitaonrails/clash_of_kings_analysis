----------------------------
-- Author: Elex
-- Date: 2025-11-19 Wednesday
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
local AbyssWarRankSubCell_ui = class("AbyssWarRankSubCell_ui")

--#ui propertys


--#function
function AbyssWarRankSubCell_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarRankSubCell_ui.new()
	CustomUtility:LoadUi("AbyssWarRankSubCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarRankSubCell_ui:initLang()
end

function AbyssWarRankSubCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarRankSubCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarRankSubCell_ui:onClickHead(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHead", pSender, event)
end

return AbyssWarRankSubCell_ui

