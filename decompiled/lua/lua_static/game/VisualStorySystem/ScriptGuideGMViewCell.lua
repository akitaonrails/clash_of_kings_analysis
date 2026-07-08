--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    GM界面 ui名称，数据展示cell                                 *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ScriptGuideGMViewCell = class("ScriptGuideGMViewCell", function ()
	return cc.Layer:create()
end)

--[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMViewCell:create()
	local view = ScriptGuideGMViewCell.new()
	Drequire("game.VisualStorySystem.ScriptGuideGMViewCell_ui"):create(view, 0)
	view:initView()
	return view
end

function ScriptGuideGMViewCell:initView()
	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_copyBtn, "复制")
end

--[[********************************************************************************************
 * refreshCell -- 刷新数据                                                                       *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMViewCell:refreshCell(info, idx)
    self.ui.m_label:setString(info.show)
	self.copy = info.copy
end

function ScriptGuideGMViewCell:onCopy()
    CCDeviceForLua:call("clipboardSetText", self.copy)
end

return ScriptGuideGMViewCell