-- @Author: tangwen
-- @Date:   2019-06-03 15:59:06
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-18 11:59:11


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
local MagicDrawCardView_ui = class("MagicDrawCardView_ui")

--#ui propertys


--#function
function MagicDrawCardView_ui:create(owner, viewType, paramTable)
	local ret = MagicDrawCardView_ui.new()
	CustomUtility:LoadUi("MagicDrawCardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function MagicDrawCardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicDrawCardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicDrawCardView_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

function MagicDrawCardView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

function MagicDrawCardView_ui:onOneTimeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOneTimeClick", pSender, event)
end

function MagicDrawCardView_ui:onTenTimeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTenTimeClick", pSender, event)
end

function MagicDrawCardView_ui:onRateClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRateClick", pSender, event)
end

function MagicDrawCardView_ui:onClickCehckBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCehckBox", pSender, event)
end

function MagicDrawCardView_ui:onClickBtnAd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAd", pSender, event)
end

return MagicDrawCardView_ui

