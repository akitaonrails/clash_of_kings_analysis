local OneKeyBuffManager = require("game.OneKeyBuff.OneKeyBuffManager")
local OneKeyBuffMainView = class("OneKeyBuffMainView", function()
    return PopupBaseView:create()
end)
OneKeyBuffMainView.__index = OneKeyBuffMainView
local cellShowNum = 6
local cellHeight = 250
local cellWidth = 640
local cellDelta = 100
------------------------------------------ OneKeyBuffMainView：主界面 Start --------------------------------------------

function OneKeyBuffMainView:create()
    local view = OneKeyBuffMainView.new()
    Drequire("game.OneKeyBuff.OneKeyBuffMainView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

--刷新状态、buff、道具信息
function OneKeyBuffMainView:refreshDetailBuffData( )
    OneKeyBuffManager:refreshDetailBuffData()
    self:refreshBuffView()
end

--刷新列表界面
function OneKeyBuffMainView:refreshBuffView(  )
    Dprint("OneKeyBuffMainView:refreshBuffView")
    -- <ItemSpec id="onekey_buff" k1="3|3"/>
    --重组buffinfo
    if OneKeyBuffManager.tempMainTbl and OneKeyBuffManager.BuffInfo then
        --重组界面列表
        for k,v in pairs(OneKeyBuffManager.BuffInfo) do
            OneKeyBuffManager.tempMainTbl[k] = v
        end
        -- dump(OneKeyBuffManager.BuffInfo, "OneKeyBuffManager.BuffInfo1111111")
        -- dump(OneKeyBuffManager.tempMainTbl, "tempMainTbltempMainTbl")
        self.ui:setTableViewDataSource('m_tableView', OneKeyBuffManager.tempMainTbl)
    end
    -- dump(OneKeyBuffManager.m_detailBuffTbl, "OneKeyBuffManager.m_detailBuffTbl")

end

function OneKeyBuffMainView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
    
    Dprint("OneKeyBuffMainView:initView")
    self.ui.m_skillNameTxt:setString(getLang("350031"))-- 350031=您可以在此预设多套增益组合方案，方便您在不同情况下自由切换。
    OneKeyBuffManager.getInfoCmd()

    if self.ui.m_finishShareNode then
        if CCCommonUtilsForLua:isFunOpenByKey("onekey_buff_cover_old") then
            -- 默认覆盖buff，"OneKeyBuffCoverOld" = "1"
            self.ui.m_finishShareNode:setVisible(true)
            self.m_oneKeyBuffCoverOld = utils.accessLocal("OneKeyBuffCoverOld", nil, "1") == "1"
            self.ui.m_shareLab:setString(getLang("6913201")) --6913201=刷新同类增益
            self.ui.m_checkBox:setVisible(self.m_oneKeyBuffCoverOld)
        else
            self.ui.m_finishShareNode:setVisible(false)
        end
    end

    return true
end

function OneKeyBuffMainView:onEnter()
    Dprint("OneKeyBuffMainView:onEnter")
    self:setTitleName(getLang("350028")) -- 350028=战争增益

    UIComponent:call("showPopupView", 0)
    self:refreshBuffView()
    registerScriptObserver(self, self.refreshDetailBuffData, "status.item.refresh")
    registerScriptObserver(self, self.refreshBuffView, "OneKyeBuff.refreshCmdInfo")
end

function OneKeyBuffMainView:onExit()
    Dprint("OneKeyBuffMainView:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "status.item.refresh")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "OneKyeBuff.refreshCmdInfo")
end

function OneKeyBuffMainView:cellSizeForTable(tab, idx)
    -- OneKeyBuffManager.BuffInfo[OneKeyBuffManager.nowIndex]
    if OneKeyBuffManager.BuffInfo and OneKeyBuffManager.BuffInfo[idx + 1] then
        -- dump(OneKeyBuffManager.BuffInfo[idx + 1], "OneKeyBuffManager.BuffInfo[idx + 1]")
        local num = 0
        for k,v in pairs(OneKeyBuffManager.BuffInfo[idx + 1].statusList) do
            num = num + 1
        end
        if num > 6 then
            return  cellWidth, cellHeight + cellDelta
        end
    end
    return cellWidth, cellHeight
end

function OneKeyBuffMainView:onClickCehckBox()
	self.m_oneKeyBuffCoverOld = not self.m_oneKeyBuffCoverOld
	utils.accessLocal("OneKeyBuffCoverOld", self.m_oneKeyBuffCoverOld and "1" or "0")
	self.ui.m_checkBox:setVisible(self.m_oneKeyBuffCoverOld)
end


return OneKeyBuffMainView