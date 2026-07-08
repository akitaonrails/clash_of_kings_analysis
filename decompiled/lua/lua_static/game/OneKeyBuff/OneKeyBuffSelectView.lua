local OneKeyBuffManager = require("game.OneKeyBuff.OneKeyBuffManager")
local OneKeyBuffSelectView = class("OneKeyBuffSelectView", function()
    return PopupBaseView:create()
end)
OneKeyBuffSelectView.__index = OneKeyBuffSelectView

------------------------------------------ OneKeyBuffSelectView：主界面 Start --------------------------------------------
function OneKeyBuffSelectView:create()
    local view = OneKeyBuffSelectView.new()
    Drequire("game.OneKeyBuff.OneKeyBuffSelectView_ui"):create(view, 0)

    if view:initView() == false then
        return nil
    end
    return view
end

function OneKeyBuffSelectView:initView()
    Dprint("OneKeyBuffSelectView:initView")

    self.ui.m_titleTxt:setString(getLang("350028"))
    
    --初始化暂存数组
    if OneKeyBuffManager.BuffInfo[OneKeyBuffManager.nowIndex] then
        OneKeyBuffManager.tempSelectTbl = clone(OneKeyBuffManager.BuffInfo[OneKeyBuffManager.nowIndex])
    else
        OneKeyBuffManager.BuffInfo[OneKeyBuffManager.nowIndex] = {}
        OneKeyBuffManager.tempSelectTbl = {}
    end
    -- dump(OneKeyBuffManager.BuffInfo, "OneKeyBuffSelectView OneKeyBuffManager.BuffInfo")
    -- dump(OneKeyBuffManager.tempSelectTbl, "OneKeyBuffManager.tempSelectTbl")
    return true
end

function OneKeyBuffSelectView:onEnter()
    Dprint("OneKeyBuffSelectView:onEnter")
    self:setTitleName(getLang("176404"))
    UIComponent:call("showPopupView", 5)
    --返回到页面时刷新
    self:refreshView()
    registerScriptObserver(self, self.refreshDetailBuffData, "status.item.refresh")
    registerScriptObserver(self, self.refreshView, "OneKeyBuffManager_refresh_selectView")
    self.ui.m_tableView:setTouchEnabled(false)
    self.ui.m_tableView:setTouchEnabled(true)
end

function OneKeyBuffSelectView:onExit()
    Dprint("OneKeyBuffSelectView:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "status.item.refresh")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "OneKeyBuffManager_refresh_selectView")
end

function OneKeyBuffSelectView:refreshView(  )
    if OneKeyBuffManager.m_detailBuffTbl then
        self.ui:setTableViewDataSource('m_tableView', OneKeyBuffManager.m_detailBuffTbl)
    end
end

--刷新状态、buff、道具信息
function OneKeyBuffSelectView:refreshDetailBuffData( )
    OneKeyBuffManager:refreshDetailBuffData()
end

function OneKeyBuffSelectView:isSelectSame(  )
    -- Dprint("OneKeyBuffSelectView check is same 00000")
    local tempTbl1 = OneKeyBuffManager.BuffInfo[OneKeyBuffManager.nowIndex]
    local tempTbl2 = OneKeyBuffManager.tempSelectTbl
    -- dump(tempTbl1, "tempTbl1")
    -- dump(tempTbl2, "tempTbl2")
    for k,v in pairs(tempTbl1.statusList) do
        if not tempTbl2.statusList[k] or not (tonumber(v.itemId) == tonumber(tempTbl2.statusList[k].itemId)) then
            -- Dprint("OneKeyBuffSelectView:isSelectSame 11111")
            return false
        end
    end
    for k,v in pairs(tempTbl2.statusList) do
        if not tempTbl1.statusList[k] or not (tonumber(v.itemId) == tonumber(tempTbl1.statusList[k].itemId)) then
            -- Dprint("OneKeyBuffSelectView:isSelectSame 222222")
            return false
        end
    end
    -- Dprint("OneKeyBuffSelectView:isSelectSame 333333")
    return true
end

function OneKeyBuffSelectView:onClickBackBtn()
    local function confirmFunc()
        -- OneKeyBuffManager.BuffInfo[OneKeyBuffManager.nowIndex] = clone(OneKeyBuffManager.tempSelectTbl)
        local sameStr = ""
        local isFirst = true
        -- dump(OneKeyBuffManager.tempSelectTbl, "OneKeyBuffManager.tempSelectTbl")
        for k,v in pairs(OneKeyBuffManager.tempSelectTbl.statusList) do
            -- dump(v.itemId, "cjycjy")
            if v.itemId then
                if isFirst then
                    isFirst = false
                else
                    sameStr = sameStr .. ";"
                end
                sameStr = sameStr .. v.itemId
            end
        end
        OneKeyBuffManager.saveInfoCmd( OneKeyBuffManager.nowIndex, sameStr )
        PopupViewController:call("goBackPopupView")
    end

    local function noFunc()
        -- self:call("closeSelf")
        -- Dprint("OneKeySV: what", what)
        PopupViewController:call("removeLastPopupView")
        PopupViewController:call("goBackPopupView")
    end
    if not self:isSelectSame() then
        --173112=您即将离开该界面，是否保存对该页面的修改？
        local view = YesNoDialog:show(getLang("173112"), confirmFunc, 0, false, noFunc)
        YesNoDialog:showCancelButton(view)
        return
    end

    confirmFunc()

    -- Dprint("OneKeyBuffSelectView:onClickBackBtn")
    -- -- 判断如果不同，则提示保存
    -- if not self:isSelectSame() then
    --     local function yesFunc()
    --         Dprint("yesFunc")
    --         OneKeyBuffManager.BuffInfo[OneKeyBuffManager.nowIndex] = OneKeyBuffManager.tempSelectTbl
    --         PopupViewController:call("goBackPopupView")
    --     end

    --     local function noFunc()
    --         Dprint("noFunc")
    --         PopupViewController:call("goBackPopupView")
    --     end
    --     --173112=您即将离开该界面，是否保存对该页面的修改？
    --     local view = YesNoDialog:show(getLang("173112"), yesFunc, 0, false, noFunc)
    --     YesNoDialog:showCancelButton(view)
    -- else
    --     PopupViewController:call("goBackPopupView")
    -- end
end

return OneKeyBuffSelectView