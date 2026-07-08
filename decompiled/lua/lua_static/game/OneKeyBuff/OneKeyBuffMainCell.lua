local OneKeyBuffManager = require("game.OneKeyBuff.OneKeyBuffManager")
local OneKeyBuffMainCell = class("OneKeyBuffMainCell", function()
    return cc.Layer:create()
end)

local touchDelta = 100
local cellShowNum = 6
local cellHeightBig = 350
local cellHeightSmall = 250
local cellWidth = 640
local cellHighPos = 200
local cellLowPos = 75

local OneKeyBuffGoodsNumState = {
    All = 0,       -- 正常
    part = 1,      -- 部分可用
    Useing = 2,      -- 正在使用
    notUsble = 3,       -- 都不可用
}

function OneKeyBuffMainCell:create(idx)
    local ret = OneKeyBuffMainCell.new()
    Drequire("game.OneKeyBuff.OneKeyBuffMainCell_ui"):create(ret)
    
    -- local function onTouch(eventType, x, y)  
    --     if eventType == "began" then  
    --         return ret:onTouchBegan(x, y)  
    --     elseif eventType == "moved" then  
    --         return ret:onTouchMoved(x, y)  
    --     else  
    --         return ret:onTouchEnded(x, y)  
    --     end
    -- end
    -- ret:setTouchEnabled(true)
    -- ret:registerScriptTouchHandler(onTouch)
    -- ret:setSwallowsTouches(false)

    return ret
end

function OneKeyBuffMainCell:refreshCell(info , idx)
    Dprint("OneKeyBuffMainCell:refreshCell ", idx)
    self.ui.tbl_buff:setTouchEnabled(false)-- 添加技能类型，修改此处，改为可滑动
    self.ui.tbl_buff2:setTouchEnabled(false)-- 添加技能类型，修改此处，改为可滑动

    self.m_index = idx + 1

    -- bg
    if DynamicResourceController2:call("checkDynamicResource", "oneKeyBuff_face") then
        Dprint("BG_zhanzhengzengyibeijing_")
        CCLoadSprite:call("loadDynamicResourceByName", "oneKeyBuff_face")
        self.ui.spr_bg1:setSpriteFrame(CCLoadSprite:call("loadResource", "BG_zhanzhengzengyibeijing_" .. self.m_index .. ".png"))
    end

    self.m_info = OneKeyBuffManager.BuffInfo[self.m_index]
    dump(self.m_info, "OneKeyBuffMainCell:refreshCell info")
    if not self.m_info then
        return false
    end

    self.ui.m_splitText:setString(getLang("350047")) --350047=未命名
    if self.m_info.name and "" ~= self.m_info.name then
        self.ui.m_splitText:setString(self.m_info.name) 
    end
    self.ui.m_renameSpr:setPositionX(self.ui.m_splitText:getContentSize().width / 2 + self.ui.m_splitText:getPositionX() + 40)
    self.ui.txt_setting:setString(getLang("350029"))-- 350029=设置增益
    self.ui.txt_use:setString(getLang("350030"))-- 350030=使用增益

    --默认只有一行
    self.ui.tbl_buff:setVisible(true)
    self.ui.tbl_buff:setPositionY(cellLowPos)
    self.ui.tbl_buff2:setVisible(false)
    self.ui.tbl_buff2:setPositionY(cellHighPos)

    if OneKeyBuffManager.BuffInfo and self.m_info.statusList then
        --类型为k，转化为整型
        local allTbl = {}
        for k,v in pairs(self.m_info.statusList) do
            table.insert(allTbl, v)
        end
        --table1
        if #allTbl <= cellShowNum then
        -- dump(allTbl, "allTblallTblallTblallTbl")
            self.ui:setTableViewDataSource('tbl_buff', allTbl)
            self.ui.node_line:setPositionY(cellHeightSmall)
            self.ui.spr_bg:setContentSize(cellWidth, cellHeightSmall)
            self.ui.spr_bg1:setPositionY(cellHeightSmall / 2)
        else
            --table 1
            local tempTbl1 = {}
            for i=1, cellShowNum do
                table.insert(tempTbl1, allTbl[i])
            end
            self.ui.tbl_buff:setVisible(true)
            self.ui.tbl_buff:setPositionY(cellHighPos)
            self.ui:setTableViewDataSource('tbl_buff', tempTbl1)
            -- dump(tempTbl1, "tempTbl1")
            --table 2
            local tempTbl2 = {}
            for i=cellShowNum + 1,#allTbl do
                table.insert(tempTbl2, allTbl[i])
            end
            self.ui.tbl_buff2:setVisible(true)
            self.ui.tbl_buff2:setPositionY(cellLowPos)
            self.ui:setTableViewDataSource('tbl_buff2', tempTbl2)
            -- dump(tempTbl2, "tempTbl2")
            self.ui.node_line:setPositionY(cellHeightBig)
            self.ui.spr_bg:setContentSize(cellWidth, cellHeightBig)
            self.ui.spr_bg1:setPositionY(cellHeightBig / 2)
        end
    else
        self.ui.tbl_buff:setVisible(false)
    end

    --刷新按钮状态
    local enoughState = self:checkEnoughState()
    if enoughState == OneKeyBuffGoodsNumState.notUsble then
        self.ui.btn_use:setEnabled(false)
    else
        self.ui.btn_use:setEnabled(true)
    end
end

function OneKeyBuffMainCell:onSetClick(  )
    OneKeyBuffManager.nowIndex = self.m_index
    Dprint("self.m_index ", self.m_index)
    local view = Drequire("game.OneKeyBuff.OneKeyBuffSelectView"):create()
    PopupViewController:addPopupInView(view)
end

function OneKeyBuffMainCell:checkEnoughState(  )
    -- 0 可用 350035=您是否要切换到此增益组合？
    -- 1 部分可用 350036=您所选择的组合中，某些道具不足，是否继续使用？
    -- 2 增益正在生效 350037=您有正在生效的增益状态，此增益状态不可叠加，若使用该组合，之前的状态将被覆盖
    -- 3 不可用
    local nowSelectedTbl = OneKeyBuffManager.BuffInfo[self.m_index]
    dump(nowSelectedTbl, "nowSelectedTblnowSelectedTbl")
    local allNum = 0
    local enoughNum = 0
    for k,v in pairs(nowSelectedTbl.statusList) do
        allNum = allNum + 1
        if v.startTime and v.endTime and tonumber(v.endTime) > tonumber(v.startTime) and v.num and tonumber(v.num) > 0 then
            Dprint("2 : ", getLang("350037"))
            return OneKeyBuffGoodsNumState.Useing
        end
        if v.num and tonumber(v.num) > 0 then
            enoughNum = enoughNum + 1
        end
    end
    if enoughNum == 0 then -- 164235=不可领取
        -- Dprint("3 : ", getLang("164235"))
        return OneKeyBuffGoodsNumState.notUsble
    elseif allNum > enoughNum then -- 部分可用
        -- Dprint("1 : ", getLang("350036"))
        return OneKeyBuffGoodsNumState.part
    elseif allNum == enoughNum then -- 部分可用
        -- Dprint("0 : ", getLang("350035"))
        return OneKeyBuffGoodsNumState.All
    end
end

function OneKeyBuffMainCell:onUseClick(  )
    local useIndex = self.m_index
    local enoughState = self:checkEnoughState()
    local oneKeyBuffCoverOld = true
    if CCCommonUtilsForLua:isFunOpenByKey("onekey_buff_cover_old") then
        oneKeyBuffCoverOld = utils.accessLocal("OneKeyBuffCoverOld", nil, "1") == "1"
    end

    local showDialog = "350035"
    if enoughState == OneKeyBuffGoodsNumState.All then
        showDialog = "350035"
    elseif enoughState == OneKeyBuffGoodsNumState.part then
        showDialog = "350036"
    elseif oneKeyBuffCoverOld and enoughState == OneKeyBuffGoodsNumState.Useing then
        showDialog = "350037"
    elseif enoughState == OneKeyBuffGoodsNumState.notUsble then
        return false
    end
    local function fun(  )
        OneKeyBuffManager.useInfoCmd(useIndex, oneKeyBuffCoverOld)
    end
    YesNoDialog:call("show", getLang(showDialog), cc.CallFunc:create(fun))-- 350036=您所选择的组合中，某些道具不足，是否继续使用？
end

function OneKeyBuffMainCell:onClickRename(  )
    local view = Drequire("game.OneKeyBuff.OneKeyBuffRename"):create(self.m_index)
    PopupViewController:addPopupView(view)
end

-- function OneKeyBuffMainCell:onTouchBegan(x, y)
--     self.m_touchType = 1
--     self.m_startTouchPt = cc.p(x, y)
--     return true
-- end

-- function OneKeyBuffMainCell:onTouchMoved(x, y)
--     if self.m_touchType == 1 then
--         if ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)) > touchDelta then
--             self.m_touchType = 0
--         end
--     end
-- end

-- function OneKeyBuffMainCell:onTouchEnded(x, y)
--     if 1 == self.m_touchType and isTouchInside(self.ui.spr_bg, x, y) then
--         Dprint("OneKeyBuffMainCell:onTouchEnded")

    -- end
-- end
return OneKeyBuffMainCell