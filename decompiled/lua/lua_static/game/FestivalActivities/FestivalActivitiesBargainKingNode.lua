--[[
    FestivalActivitiesBargainKingNode
    砍价王界面
]]

local FestivalActivitiesBargainKingNode = class("FestivalActivitiesBargainKingNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesBargainKingNode_ui"

function FestivalActivitiesBargainKingNode:ctor(actId, ccb_ui)
    CCLoadSprite:call("loadDynamicResourceByName", "BargainKing_face")
    ccb_ui = ccb_ui or default_ccb_ui
    Drequire(ccb_ui):create(self, 0)
    self.actId = actId
    self:initBase()
end

function FestivalActivitiesBargainKingNode:create(actId, ccb_ui)
    local node = FestivalActivitiesBargainKingNode.new(actId, ccb_ui)
    if node:initNode() then
        return node
    end
end

function FestivalActivitiesBargainKingNode:initNode( )

    return true
end

function FestivalActivitiesBargainKingNode:initBase()
    self.m_control = require("game.FestivalActivities.BargainKing.BargainKingController").getInstance()
    self.m_control:sendGetInfoCmd()
    if self.ui.m_curDiamond then
        local myDiamond = PlayerInfoController:getCrystalGold()
        self.ui.m_curDiamond:setString(myDiamond);
    end
    self:hideButton()
end

function FestivalActivitiesBargainKingNode:onEnter()
    registerScriptObserver(self, self.updateView, "FestivalActivitiesBargainKingNode:updateView")
    registerScriptObserver(self, self.refreshIcon, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalActivitiesBargainKingNode:onExit()
    unregisterScriptObserver(self, "FestivalActivitiesBargainKingNode:updateView")
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalActivitiesBargainKingNode:onTouchBegan(x, y)
end

function FestivalActivitiesBargainKingNode:onTouchEnded(x, y)
end

function FestivalActivitiesBargainKingNode:hideButton()
    self.ui.m_addGoodsBtn:setEnabled(true)
    self.ui.m_addSprite:setVisible(false)
    self.ui.m_selGoodsBtn:setVisible(false)
    self.ui.m_putStallBtn:setVisible(false)
    self.ui.m_btnRoot:setVisible(false)
    self.ui.m_priceNode:setVisible(false)
    self.ui.m_limitDesc:setVisible(false)
end

function FestivalActivitiesBargainKingNode:updateView()
    self.m_info = self.m_control:getBargainKingInfo()

    --[[
        rewardId    String 道具奖励id
        costPrice   int    原价(存在商品才返回)
        minPrice    int    最低价(存在商品才返回)
        nowPrice    int    现价(存在商品才返回)
        pointId     int    摊位点id(存在商品才返回) 0 代表没有放
        showBarginInfoNum   int     展示的砍价记录条数
        bargainInfo Array  我的摊位的砍价记录
            name            String  砍价人姓名
            bargain         int     砍价
            bargainTime     long    砍价时间
            isBargainKing   boolean 是否是砍价王 true false
        allGoods    Array    全部商品信息
            id              String  id
            costPrice       int     原价
            minPrice        int     最低价
            rewardId        String  道具奖励id
        nextReplaceGoodsTime    long    下次换商品时间
        nextPushKingdomTime     long    下次王国求助时间
        remainPushKingdomNum    int     剩余王国求助次数
        nextPushAllianceTime    long    下次联盟求助时间
        remainPushAllianceNum   int     剩余联盟求助次数
        remainBargainNum        Int     当前摊位剩余砍价次数
    ]]

    self:hideButton()

    if self.m_info and self.m_info.rewardId then
        -- 存在商品
        self.ui.m_addGoodsBtn:setEnabled(true)
        self.ui.m_addSprite:setVisible(false)
        self.ui.m_priceNode:setVisible(true)
        self.ui.m_originPrice:setString(self.m_info.costPrice)
        self.ui.m_minPrice:setString(self.m_info.minPrice)
        self.ui.m_curPrice:setString(self.m_info.nowPrice)
        self:refreshIcon()

        -- 是否放置
        if self.m_info.pointId and self.m_info.pointId > 0 then
            self.ui.m_btnRoot:setVisible(true)
            -- 还没有到最低价 且 还剩余砍价次数
            if self.m_info.nowPrice > self.m_info.minPrice and self.m_info.remainBargainNum > 0 then
                self.ui.m_myStallBtn:setVisible(true)
                self.ui.m_shareBtn:setVisible(true)
            else
                self.ui.m_limitDesc:setVisible(true)
            end
        else
            -- 到最低价 或 无砍价次数
            if self.m_info.nowPrice <= self.m_info.minPrice or self.m_info.remainBargainNum <= 0 then
                self.ui.m_btnRoot:setVisible(true)
                self.ui.m_myStallBtn:setVisible(false)
                self.ui.m_shareBtn:setVisible(false)
            else
                self.ui.m_putStallBtn:setVisible(true)
            end
        end

        local recordData = {}
        for index, value in ipairs(self.m_info.bargainInfo or {}) do
            value.type = "history"
            if value.isBargainKing == "1" then
                table.insert(recordData, 1, value)
            else
                table.insert(recordData, value)
            end
        end
        self.ui:setTableViewDataSource("m_tableView", recordData)
    else
        self.ui.m_selGoodsBtn:setVisible(true)
        self.ui.m_addGoodsBtn:setEnabled(true)
        self.ui.m_addSprite:setVisible(true)
        self.ui.m_priceNode:setVisible(false)
        self.ui.m_originPrice:setString("")
        self.ui.m_minPrice:setString("")
        self.ui.m_curPrice:setString("")
        self.ui.m_goodsNode:removeAllChildren()
        self.ui:setTableViewDataSource("m_tableView", {})
    end
end

function FestivalActivitiesBargainKingNode:refreshIcon()
    if not self.m_info then
        return
    end
    local _rewardIds = self.m_control:getRewardIds()
    if table.isNilOrEmpty(_rewardIds) then
        return 
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(_rewardIds[1]))
    if reward == nil then
        GlobalData:call("requestRewardData",_rewardIds[1])
    else
        local rewardArr = arrayToLuaTable(reward)
        if #rewardArr > 0 then
            local rewardData = rewardArr[1]

            self.ui.m_goodsNode:removeAllChildren()
            LibaoCommonFunc.createDataItemTouchNode({
                itemData = {
                    type = 0,
                    itemId = rewardData.value.id,
                    num = atoi(rewardData.value.num)
                },
                iconNode = self.ui.m_goodsNode,
                iconSize = 85,
                numLabel = nil,
                beTouch = false,  -- 默认可以触摸
                -- touchParentNode = self.ui.m_iconBg,
            })
            self.ui.m_goodsNode:removeChildByTag(GOODS_BG_TAG)
        end
    end
end

function FestivalActivitiesBargainKingNode:onOpenSelectGoodsRootView()
    self.m_control:resetTempGoodList()
    local view = Drequire("game.FestivalActivities.BargainKing.BargainKingGoodsRootView"):create()
    PopupViewController:addPopupView(view)
end

function FestivalActivitiesBargainKingNode:onClickSelectGoods()
    self:onOpenSelectGoodsRootView()
end

function FestivalActivitiesBargainKingNode:onClickAddGoods()
    self:onOpenSelectGoodsRootView()
end

function FestivalActivitiesBargainKingNode:onClickPutStall()
    self.m_control:placeBargainKing()
end

function FestivalActivitiesBargainKingNode:onClickBuy()
    local myDiamond = PlayerInfoController:getCrystalGold()
    -- 钻石不足
    if self.m_info and self.m_info.nowPrice and self.m_info.nowPrice > myDiamond then
        local list = LiBaoController.getInstance():getCurLiBaoMapInLua(72)
        if #list > 0 then
            local item = list[1]
            local view = myRequire("game.LiBao.LibaoCommonPopupView"):create({item})
            PopupViewController:call("addPopupView", view)
        end
    else
        self.m_control:sendBuyGoodsCmd()
    end
end

function FestivalActivitiesBargainKingNode:onClickMyStall()
    if self.m_info and self.m_info.pointId and self.m_info.pointId > 0 then
        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
            local point = WorldController:call("getPointByIndex", tonumber(self.m_info.pointId))
            WorldMapView:call("instance"):call("gotoTilePoint", point)
        else
            SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, self.m_info.pointId)
        end
        PopupViewController:call("forceClearAll", true)
    end
end

function FestivalActivitiesBargainKingNode:onClickChangeGoods()
    self:onOpenSelectGoodsRootView()
end

function FestivalActivitiesBargainKingNode:onClickMyRecord()
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross == -1 then
        local view = Drequire("game.FestivalActivities.BargainKing.BargainKingLogView"):create()
        if view then
            PopupViewController:addPopupView(view)
        end
    else
        -- 跨服状态，无法查看或放置
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end
end

function FestivalActivitiesBargainKingNode:onClickShare()
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross == -1 then
        local view = Drequire("game.FestivalActivities.BargainKing.BargainKingShareView"):create()
        if view then
            PopupViewController:addPopupView(view)
        end
    else
        -- 跨服状态，无法查看或放置
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end
end

function FestivalActivitiesBargainKingNode:onClickBtnInfo()
    local params = {}
    params.title = getLang("102271")
    params.info = getLang("52045226") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end


function FestivalActivitiesBargainKingNode:onBtnDiamondClick()
    local list = LiBaoController.getInstance():getCurLiBaoMapInLua(72)
    if #list > 0 then
        local item = list[1]
        local view = myRequire("game.LiBao.LibaoCommonPopupView"):create({item})
        PopupViewController:call("addPopupView", view)
    end
end


return FestivalActivitiesBargainKingNode
