local Activity_GoldCoinCarnival = class("Activity_GoldCoinCarnival", 
    function() 
        return PopupBaseView:create()
    end
)
Activity_GoldCoinCarnival.__index = Activity_GoldCoinCarnival
local Msg_Get_Coin_Info = "msg_get_coin_info"
local GoldCoinData = nil
-------------------------------------- 消息逻辑部分 Start --------------------------------------
local GoldCoinCmdGetInfo = class("GoldCoinCmdGetInfo", LuaCommandBase)
function GoldCoinCmdGetInfo.create()
    local ret = GoldCoinCmdGetInfo.new()
    ret:initWithName("paylottery.info")
    return ret
end

function GoldCoinCmdGetInfo:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    GoldCoinData = {}
    for key, value in pairs(tbl) do
        GoldCoinData[key] = tonumber(value)
    end
    if GoldCoinData.lastBonus == 1 then
        GoldCoinData.lastBonus = true
    else
        GoldCoinData.lastBonus = false
    end
    CCSafeNotificationCenter:call("postNotification", Msg_Get_Coin_Info)
    return true
end
-------------------------------------- 消息逻辑部分 Ended --------------------------------------

function Activity_GoldCoinCarnival:create(objId, from)
    -- body
    local view = Activity_GoldCoinCarnival.new()
    view.m_objId = objId
    view.m_from = from or 0
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
    Drequire("game.activity.GoldCoinCarnival.Activity_GoldCoinCarnival_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

function Activity_GoldCoinCarnival:initView()
    self.ui.m_titleLabel:setString(getLang("9401143"))
    self:registerTouchFuncs()
    self.hasInit = false
    self.ui.m_progress:setVisible(false)
    self.ui.m_barNumTxt:setString("")
    self.ui.m_everydayLabel:setString("")
    -- 第一版关闭
    self.ui.m_shareBaseNode:setVisible(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_participateButton, getLang("165141"))
    -- 背景显示处理
    local clipSize = self.ui.m_bgPicNode:getContentSize()
    self.m_clipNode = CCClipNode:call("create", clipSize.width, clipSize.height)
    self.ui.m_bgPicNode:addChild(self.m_clipNode)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
    local bg = CCLoadSprite:call("createSprite", "yue_ka.png")
    bg:setScale(1.3)
    bg:setAnchorPoint(cc.p(0, 0))
    self.m_clipNode:addChild(bg)

    -- 测试数据
    -- GoldCoinData = {}
    -- GoldCoinData.totalGold = 10000  -- 奖池总数
    -- GoldCoinData.maxLucky = 100     -- 最大幸运值
    -- GoldCoinData.remainGold = 0  -- 奖池剩余金币数
    -- GoldCoinData.luckyNum = 10      -- 玩家当前幸运值
    -- GoldCoinData.share = true       -- 今日是否可分享
    -- GoldCoinData.count = 1          -- 玩家已抽奖次数
    -- GoldCoinData.lastGold = 100     -- 玩家上次抽奖得到金币数
    -- GoldCoinData.lastLuckyNum = 1   --玩家上次抽奖获得幸运值
    -- GoldCoinData.getGold = 132      --玩家获取的总金币数
    -- GoldCoinData.lastBonus = true   --玩家上次抽奖暴击与否
    return true
end

function Activity_GoldCoinCarnival:onEnter()
    -- dump("Activity_GoldCoinCarnival:onEnter ~~~~~~~~~~~~~~~~~~~~~~")
    registerScriptObserver(self, self.refreshView, Msg_Get_Coin_Info)
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    -- -1不进行计数
    self.stateCount = -1
    self:getData()
end

function Activity_GoldCoinCarnival:onExit()
    -- dump("Activity_GoldCoinCarnival:onExit ~~~~~~~~~~~~~~~~~~~~~~")
    unregisterScriptObserver(self, Msg_Get_Coin_Info)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function Activity_GoldCoinCarnival:onTouchBegan(x, y)
    -- dump("Activity_GoldCoinCarnival:onTouchBegan ~~~~~~~~~~")
    -- self.touchType = nil
    if not touchInside(self.ui.m_bgNode, x, y) then
        self.touchType = 1
        return true
    -- elseif touchInside(self.ui.m_nodeProp1, x, y) then
    --     self.touchType = 2
    --     self.touch_x = x
    --     self.touch_y = y
    --     return true
    end
end

function Activity_GoldCoinCarnival:onTouchMoved(x, y)
    -- dump("Activity_GoldCoinCarnival:onTouchMoved ~~~~~~~~~~")
    -- if self.touchType == 2 and ccpSquareDistance(cc.p(self.touch_x, self.touch_y), cc.p(x, y)) > 200 then
    --     self.touchType = nil
    -- end
end

function Activity_GoldCoinCarnival:onTouchEnded(x, y)
    if self.touchType == 1 and not touchInside(self.ui.m_bgNode, x, y) then
        self:call("closeSelf")
    end
end

function Activity_GoldCoinCarnival:update()
    if self.hasInit and self.stateCount ~= -1 then
        self.stateCount = self.stateCount + 1
        if self.stateCount > 60 then
            self:getData()

        end
    end
end

function Activity_GoldCoinCarnival:onGoTowardBtn()
    if not self.hasInit then
        return
    end
    PopupViewController:call("removeAllPopupView")
    LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
end

-- 点击分享按钮
function Activity_GoldCoinCarnival:onClickShared()
    if not self.hasInit then
        return
    end
end

-- 获取数据 
function Activity_GoldCoinCarnival:getData()
    local cmd = GoldCoinCmdGetInfo.create()
    cmd:send()
    -- self:refreshView()
    self.stateCount = -1
end

function Activity_GoldCoinCarnival:refreshView()
    self.stateCount = 0
    self.hasInit = true
    if self.m_from == 0 then
        -- 活动入口进入
        self.ui.m_congratulationLabel:setString(getLang("9401144"))  -- 9401144=剩余{0}金币等你拿！ 改成 全服剩余金币
        self.ui.m_goldCionLabel:setString(tostring(GoldCoinData.remainGold))

        self.ui.m_goldCionLeftLabel:setString(getLang("9401145"))  -- 9401145=金币已累计发放{0}
        self.ui.m_goldCionLeftNumLabel:setString(tostring(GoldCoinData.totalGold - GoldCoinData.remainGold))

        self.ui.m_everydayLabel:setString(getLang("9401153"))  -- 9401153=购买任意礼包即可额外获得金币，金币数量有限先到先得！

        self.ui.m_acquireLabel:setString(getLang("9401146"))  -- 9401146=本次您已累计获得{0}金币！
        self.ui.m_goldCion2Label:setString(GoldCoinData.getGold)
    else
        if GoldCoinData.lastBonus then
            self.ui.m_congratulationLabel:setString(getLang("9401155"))    -- 9401155=恭喜有领主触发了金币大狂欢幸运暴击获得了{0}金币
        else
            self.ui.m_congratulationLabel:setString(getLang("9401151"))    --9401151=恭喜您本次购买礼包额外获得金币
        end
        self.ui.m_goldCionLabel:setString(tostring(GoldCoinData.lastGold))      
        self.ui.m_goldCionLeftLabel:setString(getLang("9401152"))     -- 9401152=幸运值增加{0}
        self.ui.m_goldCionLeftNumLabel:setString(GoldCoinData.lastLuckyNum)
        self.ui.m_goldCionLeftNumLabel:setPositionX(16)
        self.ui.m_goldSign:setVisible(false)

        -- 因暂不开发分享功能，所以这改回原提示
        -- self.ui.m_everydayLabel:setString("@乌尼 每日首次分享可以获得10幸运值")
        self.ui.m_everydayLabel:setString(getLang("9401153"))  -- 9401153=购买任意礼包即可额外获得金币，金币数量有限先到先得！

        self.ui.m_acquireLabel:setString(getLang("9401144"))        -- 9401144=剩余{0}金币等你拿！ 改成 全服剩余金币 
        self.ui.m_goldCion2Label:setString(GoldCoinData.remainGold)    
    end

    self.ui.m_barNumTxt:setString(getLang("9401147").." ".. GoldCoinData.luckyNum .."/"..GoldCoinData.maxLucky)    -- 9401147=幸运值
    if GoldCoinData.luckyNum == 0 then
        self.ui.m_progress:setVisible(false)
    else
        self.ui.m_progress:setVisible(true)
        self.ui.m_progress:setScaleX(GoldCoinData.luckyNum /GoldCoinData.maxLucky)
    end

    if GoldCoinData.remainGold <= 0 then
        self.ui.m_everydayLabel:setString(getLang("105801"))
        self.ui.m_participateButton:setEnabled(false)
    else
        self.ui.m_participateButton:setEnabled(true)
    end

end

function Activity_GoldCoinCarnival:onTipBtnClick()
    -- LuaController:call("showFAQ","45259")
    YesNoDialog:show(getLang("9401150")) 
end


return Activity_GoldCoinCarnival




 