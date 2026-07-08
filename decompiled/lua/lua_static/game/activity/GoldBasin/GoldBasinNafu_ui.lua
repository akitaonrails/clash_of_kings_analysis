-- @Author: tangwen
-- @Date:   2019-06-03 15:59:06
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-03 16:15:58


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
local GoldBasinNafu_ui = class("GoldBasinNafu_ui")

--#ui propertys


--#function
function GoldBasinNafu_ui:create(owner, viewType, paramTable)
	local ret = GoldBasinNafu_ui.new()
	CustomUtility:LoadUi("GoldBasinNafu.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function GoldBasinNafu_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldBasinNafu_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

-- function GoldBasinNafu_ui:onCleanup()
-- 	NodeSmoker:forwardFunction(self, "onCleanup")
-- end

function GoldBasinNafu_ui:onTenTimeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTenTimeClick", pSender, event)
end

function GoldBasinNafu_ui:onOneTimeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOneTimeClick", pSender, event)
end

function GoldBasinNafu_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function GoldBasinNafu_ui:onRecordClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRecordClick", pSender, event)
end

function GoldBasinNafu_ui:onPreviewClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPreviewClick", pSender, event)
end

function GoldBasinNafu_ui:onClickCehckBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCehckBox", pSender, event)
end

function GoldBasinNafu_ui:onClickCehckBox2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCehckBox2", pSender, event)
end

function GoldBasinNafu_ui:onClickBtnAd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAd", pSender, event)
end

return GoldBasinNafu_ui

