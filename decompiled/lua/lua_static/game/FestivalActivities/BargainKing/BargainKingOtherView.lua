--[[
    BargainKingOtherView
    查看别人的摊位-界面
]]

local BargainKingOtherView = class("BargainKingOtherView", PopupBaseView)

function BargainKingOtherView:create(stallUid)
    local view = BargainKingOtherView.new()
    Drequire("game.FestivalActivities.BargainKing.BargainKingOtherView_ui"):create(view)
    if view:initView(stallUid) then
        return view
    end

    return nil
end

function BargainKingOtherView:initView(stallUid)
    self.m_stallUid = stallUid
    self.m_control = require("game.FestivalActivities.BargainKing.BargainKingController").getInstance()
    self.m_control:sendGetOtherInfoCmd(self.m_stallUid)

    self:hideButton()
    return true
end

function BargainKingOtherView:onEnter()
    registerScriptObserver(self, self.updateView, "BargainKingOtherView:updateView")
    registerScriptObserver(self, self.refreshIcon, "MSG_GET_REWARD_DETAIL_BACK")
end

function BargainKingOtherView:onExit()
    unregisterScriptObserver(self, "BargainKingOtherView:updateView")
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function BargainKingOtherView:hideButton()
    self.ui.m_bargainBtn:setVisible(false)
end

function BargainKingOtherView:updateView(paramsDict)
    local tempParams = dictToLuaTable(paramsDict)
    self.m_info = tempParams.params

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
        isBargain           boolean 是否砍过价
        remainBargainNum    Int     当前摊位剩余砍价次数
    ]]

    self:hideButton()

    if self.m_info and self.m_info.rewardId then
        self.m_info.pointId = tonumber(self.m_info.pointId)
        self.m_info.costPrice = atoi(self.m_info.costPrice)
        self.m_info.minPrice = atoi(self.m_info.minPrice)
        self.m_info.nowPrice = atoi(self.m_info.nowPrice)
        self.m_info.remainBargainNum = atoi(self.m_info.remainBargainNum)

        -- 存在商品
        self.ui.m_bargainBtn:setVisible(true)
        self.ui.m_originPrice:setString(self.m_info.costPrice)
        self.ui.m_minPrice:setString(self.m_info.minPrice)
        self.ui.m_curPrice:setString(self.m_info.nowPrice)
        self:refreshIcon()

        if self.m_info.isBargain == "1" then
            -- 已经砍过
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_bargainBtn, getLang("52045253"))  -- 52045253=已砍过！
            self.ui.m_bargainBtn:setEnabled(false)
        elseif self.m_info.remainBargainNum > 0 then
            -- 自己未砍过价，且该摊位砍价次数未满
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_bargainBtn, getLang("52045251"))  -- 52045251=帮砍一刀
            self.ui.m_bargainBtn:setEnabled(true)
        else
            -- 砍价次数已达上限
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_bargainBtn, getLang("52045251"))  -- 52045251=帮砍一刀
            self.ui.m_bargainBtn:setEnabled(false)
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
        self.ui.m_bargainBtn:setVisible(false)
        self.ui.m_originPrice:setString("")
        self.ui.m_minPrice:setString("")
        self.ui.m_curPrice:setString("")
        self.ui:setTableViewDataSource("m_tableView", {})
    end
end

function BargainKingOtherView:refreshIcon()
    if not self.m_info or not self.m_info.rewardId then
        return
    end
    local _rewardIds = string.split(self.m_info.rewardId,";")  
    local reward = GlobalData:call("getCachedRewardData", tostring(_rewardIds[1]))
    if reward == nil then
        GlobalData:call("requestRewardData",self.m_info.rewardId)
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
                iconSize = 94,
                numLabel = nil,
                -- beTouch = true,   默认可以触摸
                -- touchParentNode = self.ui.m_iconBg,
            })
            self.ui.m_goodsNode:removeChildByTag(GOODS_BG_TAG)
        end
    end
end

function BargainKingOtherView:onClickBargain()
    self.m_control:sendBargainCmd(self.m_stallUid)
end

function BargainKingOtherView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return BargainKingOtherView
