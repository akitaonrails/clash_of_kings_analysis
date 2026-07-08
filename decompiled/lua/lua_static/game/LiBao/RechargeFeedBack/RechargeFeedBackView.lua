local RechargeFeedBackView = class("RechargeFeedBackView", 
    function() 
        return PopupBaseView:create()
    end
)
RechargeFeedBackView.__index = RechargeFeedBackView

local Music_Sfx_buyconfirm = "ui_buyconfirm_v2"  -- 购买完礼包，弹出礼包内容确认界面的时候

function RechargeFeedBackView:checkResOk()
    return DynamicResourceController2:call("checkDynamicResource", "RechargeFeedBack_face")
end

function RechargeFeedBackView.create(data)
    -- body
    local view = RechargeFeedBackView.new()
    local result = view:checkResOk()
    if not result then
        dump( " RechargeFeedBackView checkResOk failed ~~~~~~")
        return nil
    end
    CCLoadSprite:call("loadDynamicResourceByName", "RechargeFeedBack_face")

    Drequire("game.LiBao.RechargeFeedBack.RechargeFeedBackView_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
end

function RechargeFeedBackView:initView(data)
    self.m_data = dictToLuaTable(data)
    -- -- dump(self.m_data, " RechargeFeedBackView data is: ", 10)
    -- self.m_data = {
    --     ["gold_doller"] = "30000",
    --     ["product_id"]  = "gold_5",
    --     ["rewards"] = {
    --         {
    --             ["type"]  = "7",
    --             ["value"] = {
    --                 ["count"]      = "2460",
    --                 ["itemId"]     = "200216",
    --                 ["para1"]      = "7",
    --                 ["para2"]      = "1",
    --                 ["para3"]  = "7200",
    --                 ["rewardAdd"]  = "100",
    --                 ["uuid"] = "86237dd,ef14548e18da3df89816afdc2",
    --                 ["vanishTime"] = "0",
    --             },
    --         },
    --         {
    --             ["type"]  = "7",
    --             ["value"] = {
    --                 ["count"]      = "5125",
    --                 ["itemId"]     = "200208",
    --                 ["para1"]      = "3",
    --                 ["para2"]      = "1",
    --                 ["para3"]  = "7200",
    --                 ["rewardAdd"]  = "100",
    --                 ["uuid"] = "91cb080,5300c46e9b63996955d5b5b56",
    --                 ["vanishTime"] = "0",
    --             },
    --         },
    --         {
    --             ["type"]  = "7",
    --             ["value"] = {
    --                 ["count"]      = "2400",
    --                 ["itemId"]     = "200206",
    --                 ["para1"]      = "6",
    --                 ["para2"]      = "1",
    --                 ["para3"]  = "7200",
    --                 ["rewardAdd"]  = "100",
    --                 ["uuid"] = "e8ae06c,56d1045f0b8f9dff8670d676e",
    --                 ["vanishTime"] = "0",
    --             },
    --         },
    --         {
    --             ["type"]  = "7",
    --             ["value"] = {
    --                 ["count"]      = "370",
    --                 ["itemId"]     = "200202",
    --                 ["para1"]      = "1",
    --                 ["para2"]      = "1",
    --                 ["para3"]  = "28800",
    --                 ["rewardAdd"]  = "30",
    --                 ["uuid"] = "c9118b,13ea074deaaf783c5d5b352a82",
    --                 ["vanishTime"] = "0",
    --             },
    --         },
    --         {
    --             ["type"]  = "7",
    --             ["value"] = {
    --                 ["count"]      = "1400",
    --                 ["itemId"]     = "200335",
    --                 ["para1"]      = "104",
    --                 ["para2"]      = "5000000",
    --                 ["rewardAdd"]  = "40",
    --                 ["uuid"]       = "5c5f63845e9b40799a23f49e210cd19c",
    --                 ["vanishTime"] = "0",
    --             }
    --         },
    --         {
    --             ["type"]  = "7",
    --             ["value"] = {
    --                 ["count"]      = "1400",
    --                 ["itemId"]     = "200305",
    --                 ["para1"]      = "101",
    --                 ["para2"]      = "5000000",
    --                 ["rewardAdd"]  = "40",
    --                 ["uuid"]       = "91cb90e995e34038929f17409bdcdc08",
    --                 ["vanishTime"] = "0",
    --             }
    --         },
    --     },
    --     ["toward_type"] = 0,
    -- }

    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    -- 初始化数据
    local selfSize = self.ui.m_belowNode:getContentSize()
    -- dump("selfSize width:"..selfSize.width.." height:"..selfSize.height)

    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local realSize = getWinSize()
    if m_bIsPad then
        realSize = CCSize(realSize.width/2.4, realSize.height/2.4)
    end

    local scaleNum = realSize.height / selfSize.height
    -- dump(scaleNum, " scaleNum is: ")
    self.ui.m_belowNode:setScale(scaleNum)
    self.ui.m_fireSprite:setScaleX(2/scaleNum)

    self:registerTouchFuncs()

    self:initViewData()
    self:initSpine()
    -- self:initDataView()
    return true 
end

function RechargeFeedBackView:onEnter()
    -- dump("RechargeFeedBackView:onEnter() ~~~~~~~~~~~~~~~~ ")
    SoundController:call("playEffects", Music_Sfx_buyconfirm)
end

function RechargeFeedBackView:onCleanup()
    LiBaoController.getInstance():getLibaoPayedOkViewEvent():emit()
end

function RechargeFeedBackView:onExit()
    -- dump("RechargeFeedBackView:onExit() ~~~~~~~~~~~~~
    -- if self.m_data.toward_type and self.m_data.toward_type > 0 then
    --     CCSafeNotificationCenter:call("postNotification", "toward_after_giftReward", CCInteger:create(self.m_data.toward_type))
    -- end
    self:setAutoMoveToBottomTimer(false)
end


function RechargeFeedBackView:onTouchBegan(x, y)
    -- dump("RechargeFeedBackView:onTouchBegan ~~~~~~~~~~")
    return true
end

function RechargeFeedBackView:onTouchMoved(x, y)
    -- dump("RechargeFeedBackView:onTouchMoved ~~~~~~~~~~")
end

function RechargeFeedBackView:onTouchEnded(x, y)
    -- dump("RechargeFeedBackView:onTouchEnded ~~~~~~~~~~")
end

function RechargeFeedBackView:onOkButtonClick()
    postNotification("msg_update_libao_view")
    gNotifierCenter:trigger("payment_finish_close_ui")
    PopupViewController:call("removeLastPopupView")

end

function RechargeFeedBackView:initViewData()

    local showLevel = 1
    if self.m_data.product_id == "gold_4" 
        or self.m_data.product_id == "gold_5" 
        then
        -- 高
        showLevel = 3
    elseif self.m_data.product_id == "gold_2" 
        or self.m_data.product_id == "gold_3" 
        then
        -- 中
        showLevel = 2
    else
        -- 低
        showLevel = 1
    end

    self.m_showLevel = showLevel

    if self.m_showLevel == 1 then
        self.ui.m_fireSprite:setVisible(false)
    else
        local path =self.rootPath.. "skinparticle/"
        -- 火焰粒子
        for i = 0, 3 do
            local particle = ParticleController:call("createParticleForLua", path.."Payment_"..i)
            particle:setContentSize(cc.size(9999, 9999))
            self.ui.m_fireEffectNode:addChild(particle)
            -- self.ui.m_numEffectNode:addChild(particle)
            particle:setPositionY(20)
        end
    end

    local gold_doller = self.m_data.gold_doller
    local liaboMulIns = require('game.activity.LibaoMultiple.LibaoMultipleMgr').getInstance()
    if liaboMulIns:isStatusActive() then
        --周年首充双倍做特殊处理，每个档位要单独处理是否购买过，如果第一次购买，则显示双倍
        if liaboMulIns:getActId() == "57615" then 
            for _, v in pairs(liaboMulIns.m_curData.productArr) do
                if self.m_data.product_id == v.product_id and v.state ~= "1" then 
                    dump(v)
                    local mul_num = liaboMulIns:getMultiple() or 2
                    gold_doller = tostring(atoi(gold_doller) * mul_num)
                end
            end
        else
            local mul_num = liaboMulIns:getMultiple() or 2
            gold_doller = tostring(atoi(gold_doller) * mul_num)
        end
    end

    -- dump(gold_doller)
    self.ui.m_goldNumText:setString(gold_doller)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("confirm"))
    self.ui.m_addTxt1:setString(getLang("101093"))
    self.ui.m_addTxt2:setString(getLang("101094"))
    self.ui.m_addTxt3:setString(getLang("101095"))
end

local animLevel = {"diji", "zhongji", "gaoji"}
local animStatue = {"xl_", "dj_"}
function RechargeFeedBackView:initSpine()
    local altas = self.rootPath .. "sk_RechargeFeedBack.atlas"
    local json = self.rootPath .. "skinparticle/RechargeFeedBack.json"

    if not cc.FileUtils:getInstance():isFileExist(json)
        or not cc.FileUtils:getInstance():isFileExist(altas) 
        then
        -- dump(" json exit "..tostring(cc.FileUtils:getInstance():isFileExist(json)))
        -- dump(" altas exit "..tostring(cc.FileUtils:getInstance():isFileExist(altas)))
        return
    end
    
    local animationObj = IFSkeletonAnimation:call("create", json, altas)
    if animationObj then
        self.ui.m_flagBGNode:addChild(animationObj)
    else
        return
    end

    self.animationObj = animationObj
    self.animationObj:setAnimation(0, "xl_"..animLevel[self.m_showLevel], false)

    local function CallBack(event)
        -- dump(event, " CallBack ")
        if event.animation == "xl_"..animLevel[self.m_showLevel] then
            -- self.animationObj:setAnimation(0, "dj_"..animLevel[self.m_showLevel], true)
            self:animFinishShow()
        end
    end
    animationObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
    animationObj:setContentSize(cc.size(9999, 9999))
end

function RechargeFeedBackView:animFinishShow()
    local path =self.rootPath.. "skinparticle/"
    -- icon粒子
    for i = 0, 3 do
        local particle = ParticleController:call("createParticleForLua", path.."Paycoin_"..i)
        particle:setContentSize(cc.size(9999, 9999))
        self.ui.m_goldEffectNode:addChild(particle)
    end
    
    local baseNode = cc.Node:create()
    baseNode:setPositionX(-100)
    self.ui.m_numEffectNode:addChild(baseNode)
    -- 金币数量粒子
    for i = 0, 2 do
        local particle = ParticleController:call("createParticleForLua", path.."Paynumber_"..i)
        -- particle:setContentSize(cc.size(9999, 9999))
        baseNode:addChild(particle)
    end

    local act2 = cc.MoveTo:create(0.5, cc.p(200, 0))
    local ease2 = cc.EaseExponentialOut:create(act2)
    local rmv = cc.RemoveSelf:create()
    baseNode:runAction(cc.Sequence:create(ease2, rmv))

    -- m_numEffectNode
    self:initDataView()
end
function RechargeFeedBackView:getRewardItemList(rewardList)
    local itemList = {}
    
    local equipList = {}
    for _, reward in pairs(rewardList) do
        local newTbl = {}
        newTbl.type = 0
        local rewardType = tonumber(reward.type)
        if rewardType == RewardTypeConfig.R_GOODS then
            newTbl.itemId = reward.value.itemId
            newTbl.num = tonumber(reward.value.rewardAdd)
            itemList[#itemList + 1] = newTbl
        elseif rewardType == RewardTypeConfig.R_EQUIP then
            dump(reward, "RechargeFeedBackView:getRewardItemList equip reward is: ")
            newTbl.itemId = reward.value.itemId
            if not equipList[newTbl.itemId] then
                newTbl.num = tonumber(reward.value.rewardAdd) or 1
                newTbl.type = 1
                itemList[#itemList + 1] = newTbl
                equipList[newTbl.itemId] = newTbl
            else
                -- 已存在该装备，则合并
                equipList[newTbl.itemId].num = equipList[newTbl.itemId].num + (tonumber(reward.value.rewardAdd) or 1)
            end
        elseif rewardType == RewardTypeConfig.R_EQUIPMENT_GEM then
            local prev_item = table.find(itemList, function(cur)
                return cur.itemId == reward.value.id
            end)

            if not prev_item then
                newTbl.itemId = reward.value.id
                newTbl.num = tonumber(reward.value.rewardAdd) or 1
                newTbl.type = 3
                table.insert(itemList,newTbl)
            else
                prev_item.num = prev_item.num + (tonumber(reward.value.rewardAdd) or 1)
            end
        else
            newTbl.num = reward.value
            newTbl.itemId = reward.type
            itemList[#itemList + 1] = newTbl
        end
    end
    return itemList
end

function RechargeFeedBackView:setAutoMoveToBottomTimer( bStart )
    if self.timerId then 
        self:getScheduler():unscheduleScriptEntry(self.timerId)
        self.timerId = nil
    end
    if  self.timerIdDelay  then 
        self:getScheduler():unscheduleScriptEntry(self.timerIdDelay)
        self.timerIdDelay = nil
    end
    if bStart then 
        local function autoMove2Bottom( dt )
            local curOffset = self.ui.m_listTableView:getContentOffset()
            -- dump(curOffset, "curOffset+++")
            if curOffset.y >= 0 then 
                self:setAutoMoveToBottomTimer(false)
                return 
            end
            curOffset.y = curOffset.y + 5
            self.ui.m_listTableView:setContentOffset(curOffset)
        end
        if self.dataTbl and #self.dataTbl > 5 then
            local function delayTime(dt)
                self:getScheduler():unscheduleScriptEntry(self.timerIdDelay)
                self.timerIdDelay = nil
                self.timerId = tonumber(self:getScheduler():scheduleScriptFunc(autoMove2Bottom, 0.05, false))  
            end
            self.timerIdDelay = tonumber(self:getScheduler():scheduleScriptFunc(delayTime, 1.4, false))  
        end
    end
end

function RechargeFeedBackView:addBuyLibaoCountInfo()
    dump("RechargeFeedBackView:addBuyLibaoCountInfo+++")
    if self.buyLibaoCountLabel then 
        self.buyLibaoCountLabel:removeFromParent()
        self.buyLibaoCountLabel = nil
    end
    local count = LiBaoController.getInstance():getBuyLiBaoCount()
    if not count or count <= 1 then 
        dump("count is not ok347+++")
        return
    end
    local label = cc.LabelBMFont:create("x"..count, "pve_fnt_boss.fnt")
    if label then
        label:setScale(0.66)
        self.ui.m_nodeBuyLibaoCount:addChild(label)
        self.ui.m_nodeBuyLibaoCount:setVisible(true)
        self.buyLibaoCountLabel = label
    end
    LiBaoController.getInstance():setBuyLiBaoCount(0)
end

function RechargeFeedBackView:initDataView()
     -- 基本信息描述滑动
     local tbl = self:getRewardItemList(self.m_data.rewards)
     for i, data in pairs(tbl) do
        data.parent = self.ui.m_listNode
     end

     local tmp = {}
     for k,v in pairs(tbl) do 
        table.insert(tmp,1,v)
     end
     tbl = tmp
     self.dataTbl = tbl
     self.ui:setTableViewDataSource("m_listTableView", tbl)
     self:setAutoMoveToBottomTimer(true)
     self:addBuyLibaoCountInfo()
end


return RechargeFeedBackView
 