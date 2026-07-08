----------------------------
-- Author: Elex
-- Date: 2019-09-25 Wednesday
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
local GodGiftLuckyGuyCell_ui = class("GodGiftLuckyGuyCell_ui")

--#ui propertys


--#function
function GodGiftLuckyGuyCell_ui:create(owner, viewType, paramTable)
	local ret = GodGiftLuckyGuyCell_ui.new()
	CustomUtility:LoadUi("GodGiftLuckyGuyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GodGiftLuckyGuyCell_ui:initLang()
end

function GodGiftLuckyGuyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GodGiftLuckyGuyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return GodGiftLuckyGuyCell_ui

