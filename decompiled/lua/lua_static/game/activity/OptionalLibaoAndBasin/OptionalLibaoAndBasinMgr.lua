--[[
Author: zhaibin
Date: 2021-08-26 16:19:45
LastEditTime: 2021-08-27 10:31:32
LastEditors: zhaibin
Description: cok 文化狂欢节 -- 自选礼包管理类
--]]

-- 管理类 继承 自选礼包
local superClass = require("game.activity.OptionalLibao.OptionalLibaoMgr")
local OptionalLibaoAndBasinMgr = class("OptionalLibaoAndBasinMgr", superClass)

local _instance = nil
function OptionalLibaoAndBasinMgr.getInstance()
    if _instance == nil then
        _instance = OptionalLibaoAndBasinMgr.new("57634","OptionalLibao_face","choice_carnival")
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function OptionalLibaoAndBasinMgr:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        if self:isResReady(  ) then
            view = Drequire("game.activity.OptionalLibaoAndBasin.OptionalLibaoAndBasinView"):create(1)
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function OptionalLibaoAndBasinMgr:getLocalData( )
    local tabTextTbl = {}
    local tabTextStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getActId(), "para1")
    if not string.isNilOrEmpty(tabTextStr) then
        local text_tbl = string.split(tabTextStr, "|")
        for k,v in ipairs(text_tbl) do
            tabTextTbl[k] = v
        end
    end
    return tabTextTbl, self:getActId()
end

return OptionalLibaoAndBasinMgr