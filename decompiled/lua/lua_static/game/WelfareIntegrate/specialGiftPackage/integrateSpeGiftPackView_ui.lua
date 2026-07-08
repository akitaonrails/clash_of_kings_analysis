----------------------------
-- Author: Elex
-- Date: 2018-07-18 Wednesday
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
local integrateSpeGiftPackView_ui = class("integrateSpeGiftPackView_ui")

--#ui propertys


--#function
function integrateSpeGiftPackView_ui:create(owner, viewType, paramTable)
	local ret = integrateSpeGiftPackView_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("integrateSpeGiftPackView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateSpeGiftPackView_ui:initLang()
end

function integrateSpeGiftPackView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateSpeGiftPackView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateSpeGiftPackView_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

function integrateSpeGiftPackView_ui:onBuyBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyBtnClick", pSender, event)
end

return integrateSpeGiftPackView_ui

