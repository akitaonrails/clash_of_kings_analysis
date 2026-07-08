----------------------------
-- Author: Elex
-- Date: 2024-06-20 Thursday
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
local SkyCityShopClubApplyTipsView_ui = class("SkyCityShopClubApplyTipsView_ui")

--#ui propertys


--#function
function SkyCityShopClubApplyTipsView_ui:create(owner, viewType, paramTable)
	local ret = SkyCityShopClubApplyTipsView_ui.new()
	CustomUtility:LoadUi("SkyCityShopClubApplyTipsView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityShopClubApplyTipsView_ui:initLang()
	LabelSmoker:setText(self.m_lbHint, "52691806")
	LabelSmoker:setText(self.m_titleLabel, "107527")
end

function SkyCityShopClubApplyTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityShopClubApplyTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyCityShopClubApplyTipsView_ui

