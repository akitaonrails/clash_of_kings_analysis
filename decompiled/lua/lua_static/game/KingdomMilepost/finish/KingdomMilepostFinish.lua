

local KingdomMilepostFinish = class("KingdomMilepostFinish",  function( )
    return PopupBaseView:create()
end)


function KingdomMilepostFinish:create(data)
    local view = KingdomMilepostFinish.new()
    Drequire("game.KingdomMilepost.finish.KingdomMilepostFinish_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
    return nil
end

function KingdomMilepostFinish:initView(data)
    self.data = data

    self.ui.m_pic:setSpriteFrame(CCLoadSprite:call("loadResource", self.data.pic..".png"))
    self.ui.m_stageNum:setSpriteFrame(CCLoadSprite:call("loadResource", "wangguorenwu_"..self.data.stage..".png"))

    --683945	王国{0}，本阶段里程碑完成！
    self.ui.m_title:setString(getLang("683945",GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId") ))
    self.ui.m_title2:setString(getLang("683946")) --683946	综合评级
    self.ui.m_title3:setString(getLang("683947")) --683947	阶段奖励：

    for index = 2, 1,-1 do
        self.ui["m_star"..index]:setVisible( index <= data.starNum ) --处理星星是否获得
    end
    --rewardStatus	int		阶段奖励领奖状态 0 未领奖 1 能领奖 2 已领奖
    if data.rewardStatus==0 or data.rewardStatus==2 then 
        self.ui.m_getRewardBtn:setEnabled(false)
    else
        self.ui.m_getRewardBtn:setEnabled(true)
    end
    if data.rewardStatus==0 or data.rewardStatus==1 then 
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("561018"))--561018=领取
    else 
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("45005633"))--45005633=已领取
    end

    registerScriptObserver(self, self.justUpdateRewardIcon, MSG_GET_REWARD_DETAIL_BACK)
    self:justUpdateRewardIcon()

    self.ui.m_label1:setString(getLang("107500")) --107500=任务
    self.ui.m_label2:setString(getLang("623070")) --623070=进度
    self.ui.m_label3:setString(getLang("683946")) --683946	综合评级

    local subs = {}
    for _, v in pairs(data.subTask) do
        for _, s in pairs(v) do
            table.insert(subs, s)
        end
    end
    self.ui:setTableViewDataSource("m_subTaskList", subs)

    --multiple	String		奖励倍率小数 1.0
    self.multipleLabel = Drequire("game.components.SimpleBitmapLabel").new()
    self.multipleLabel:setFontPrefix("wangguorenwu_biaoqian_")
    self.multipleLabel:setSpace(-10)
    self.multipleLabel:setString( string.join("",  "x", tostring(data.multiple*100), "%" ))
    self.ui.m_mul:addChild( self.multipleLabel )

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("681986")) --681986=完成
    return true
end

function KingdomMilepostFinish:justUpdateRewardIcon()
    local  rewards = arrayToLuaTable(GlobalData:call("getCachedRewardData", self.data.rewardid))
    if  table.isNilOrEmpty(rewards) then
        GlobalData:call("shared"):call("requestRewardData", self.data.rewardid)
    else
        self.ui:setTableViewDataSource("m_rewardList", rewards)
        unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
    end
end

function KingdomMilepostFinish:onGetRewardClick()
    KingdomMilepostController.getInstance():getReqGetStageReward(self.data.stage, function()
        self.data.rewardStatus=2
        self.ui.m_getRewardBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("45005633"))--45005633=已领取
    end)
end

function KingdomMilepostFinish:onOkClick()
    self:call("closeSelf")
end

return KingdomMilepostFinish