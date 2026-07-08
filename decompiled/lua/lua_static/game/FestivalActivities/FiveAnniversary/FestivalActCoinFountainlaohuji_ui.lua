----------------------------
-- Author: Elex
-- Date: 2019-07-19 Friday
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
local FestivalActCoinFountainlaohuji_ui = class("FestivalActCoinFountainlaohuji_ui")

--#ui propertys


--#function
function FestivalActCoinFountainlaohuji_ui:create(owner, viewType, paramTable)
	local ret = FestivalActCoinFountainlaohuji_ui.new()
	CustomUtility:LoadUi("FestivalActCoinFountainlaohuji.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActCoinFountainlaohuji_ui:initLang()
end

function FestivalActCoinFountainlaohuji_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActCoinFountainlaohuji_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActCoinFountainlaohuji_ui:onClickOKBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOKBtn", pSender, event)
end

return FestivalActCoinFountainlaohuji_ui

