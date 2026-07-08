--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       道具类型 上锁模块                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BaseLockModule = Drequire("game.ArkhamFactory.RoomLockModule.BaseLockModule")
local GoodsLockModule = class("GoodsLockModule", BaseLockModule)

--[[********************************************************************************************
 * initData -- 初始化 自身模块数据，重写父类方法                                                    *
 *                                                                                             *
 *=============================================================================================]]
 function GoodsLockModule:initData()
    self._unLockBtnLang = "52236991" --解锁
end

--[[********************************************************************************************
 * getLockNode -- 获取 未解锁 状态时 视图节点                                                      *
 *                                                                                             *
 *=============================================================================================]]
function GoodsLockModule:getLockNode()
    if self.lockNode ~= nil then 
        return self.lockNode
    end

    self.lockNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomLockModule.GoodsLockModuleLockNode_ui"):create(self.lockNode, 0)
    local lock_para = string.split(self.config.lock_para, "|")
    -- local goodsNum = {}
    -- for _, v in pairs(lock_para) do
        -- local goods_num = string.split(v, ";")
        -- local item = {}
        -- item.itemId = goods_num[1]
        -- item.num = goods_num[2]
        -- table.insert(goodsNum, item)
    -- end
    --dump(goodsNum, "解锁需要的物品")
    -- self.lockNode.ui:setTableViewDataSource("m_needGoodsList", goodsNum)

    local iconWidth = 90
    local startX = (self.lockNode.ui.m_goodsContent:getContentSize().width - #lock_para*iconWidth)/2 + iconWidth/2
    local curIndex = 0
    local hasAllItem = true
    for _, v in pairs(lock_para) do
        local goods_num = string.split(v, ";")
        local itemData = {quiz =1 ,itemId = goods_num[1], type = 0, num = tonumber(goods_num[2])}
        local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
        item:setAnchorPoint(ccp(0.5, 0.5))
        item:refreshCell( itemData)
        item:setPositionX( startX + curIndex*iconWidth)
        self.lockNode.ui.m_goodsContent:addChild(item)
        curIndex = curIndex + 1

        local num = self:getItemNumById(goods_num[1])
        item:showCurNum(num)
        if tonumber(num) < tonumber(goods_num[2]) then 
            hasAllItem = false
        end
    end
    
    self.lockNode.ui.m_unlockBtn:setEnabled(hasAllItem)

    self.lockNode.ui.m_des:setString(getLang("672453")) --672453=需要下列道具
    CCCommonUtilsForLua:setButtonTitle(self.lockNode.ui.m_unlockBtn, self:unLockBtnLang())
    self.lockNode.onLock = function()
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        --dump(self.config)
        self:unLock()
    end
    return self.lockNode
end

function GoodsLockModule:getItemNumById(itemId)
    local info = ToolController:call("getToolInfoByIdForLua",tonumber(itemId))
    local itemNum = (info == nil) and 0 or info:call("getCNT")
    return itemNum
end

--[[********************************************************************************************
* OnUnLockFailed -- 当解锁房间失败时，调用此函数                                                   *
*                   重写父类函数                                                                *
*                                                                                             *
* PARMA:                                                                                      *
*       netData : 当解锁房间失败时回传的网络数据                                                   *
*                                                                                             *
*=============================================================================================]]
function GoodsLockModule:OnUnLockFailed(netData)
    if netData == nil or netData.errorCode == nil then return end
    --类似道具不足的提示
    LuaController:flyHint("", "", getLang(netData.errorCode))
end

return GoodsLockModule