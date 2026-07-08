local RechargeFeedBackDefaultView = class("RechargeFeedBackDefaultView", 
    function() 
        return PopupBaseView:create()
    end
)
RechargeFeedBackDefaultView.__index = RechargeFeedBackDefaultView

local Music_Sfx_buyconfirm = "ui_buyconfirm_v2"  -- 购买完礼包，弹出礼包内容确认界面的时候
function RechargeFeedBackDefaultView.create(data)
    -- body
    local view = RechargeFeedBackDefaultView.new()
    -- view:setTitleName(getLang("9401189"))   --9401189=金币许愿池
    Drequire("game.LiBao.RechargeFeedBack.RechargeFeedBackDefaultView_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
end

function RechargeFeedBackDefaultView:initView(data)
    -- 初始化数据
    self:registerTouchFuncs()

    self.m_data = dictToLuaTable(data)
    -- dump(self.m_data, " RechargeFeedBackDefaultView data is: ", 10)

    self.ui.m_goldNumText:setString(self.m_data.gold_doller)
    self.ui.m_goldTitleText:setString(getLang("107502"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("confirm"))
    self.ui.m_addTxt1:setString(getLang("101093"))
    self.ui.m_addTxt2:setString(getLang("101094"))
    self.ui.m_addTxt3:setString(getLang("101095"))

    self:initDataView()
    return true 
end

function RechargeFeedBackDefaultView:onEnter()
    -- dump("RechargeFeedBackDefaultView:onEnter() ~~~~~~~~~~~~~~~~ ")
    SoundController:call("playEffects", Music_Sfx_buyconfirm)
end

function RechargeFeedBackDefaultView:onExit()
    -- dump("RechargeFeedBackDefaultView:onExit() ~~~~~~~~~~~~~
    if self.m_data.toward_type and self.m_data.toward_type > 0 then
        CCSafeNotificationCenter:call("postNotification", "toward_after_giftReward", CCInteger:create(self.m_data.toward_type))
    end
end


function RechargeFeedBackDefaultView:onTouchBegan(x, y)
    -- dump("RechargeFeedBackDefaultView:onTouchBegan ~~~~~~~~~~")
    return true
end

function RechargeFeedBackDefaultView:onTouchMoved(x, y)
    -- dump("RechargeFeedBackDefaultView:onTouchMoved ~~~~~~~~~~")
end

function RechargeFeedBackDefaultView:onTouchEnded(x, y)
    -- dump("RechargeFeedBackDefaultView:onTouchEnded ~~~~~~~~~~")
end

function RechargeFeedBackDefaultView:onClickCollectBtn()
    PopupViewController:call("removeLastPopupView")
end

function RechargeFeedBackDefaultView:getRewardItemList(rewardList)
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
        else
            newTbl.num = reward.value
            newTbl.itemId = reward.type
            itemList[#itemList + 1] = newTbl
        end
    end
    return itemList
end

function RechargeFeedBackDefaultView:addBuyLibaoCountInfo()
    dump("RechargeFeedBackDefaultView:addBuyLibaoCountInfo+++")
    if self.buyLibaoCountLabel then 
        self.buyLibaoCountLabel:removeFromParent()
        self.buyLibaoCountLabel = nil
    end
    local count = LiBaoController.getInstance():getBuyLiBaoCount()
    if not count or count <= 1 then 
        dump("count is not ok108+++")
        return
    end
    local label = cc.LabelBMFont:create("x"..count, "pve_fnt_boss.fnt")
    if label then
        label:setScale(0.66)
        label:setPosition(self.ui.m_sprBuyCountBg:getPosition())
        self.ui.m_nodeBuyLibaoCount:addChild(label)
        self.ui.m_nodeBuyLibaoCount:setVisible(true)
        self.buyLibaoCountLabel = label
    end
    LiBaoController.getInstance():setBuyLiBaoCount(0)
end

function RechargeFeedBackDefaultView:initDataView()
     -- 基本信息描述滑动
     local tbl = self:getRewardItemList(self.m_data.rewards)
     for i, data in pairs(tbl) do
        data.parent = self.ui.m_infoList
     end

     self.ui:setTableViewDataSource("m_pTableView1", tbl)
     self:addBuyLibaoCountInfo()
end

return RechargeFeedBackDefaultView
 