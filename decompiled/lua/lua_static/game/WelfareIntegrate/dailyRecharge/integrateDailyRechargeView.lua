
local integrateDailyRechargeView = class("integrateDailyRechargeView", function()
    return cc.Layer:create()
end)

function integrateDailyRechargeView:create(viewSize)
    local view = integrateDailyRechargeView.new()
    Drequire("game.WelfareIntegrate.dailyRecharge.integrateDailyRechargeView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

local sprTbl = {
    spr1={bottom={"richangfulibaoxiang1fx1","richangfulibaoxiang1fx2"},top={"richangfulibaoxiang1_star"}}, 
    spr2={bottom={"richangfulibaoxiang2fx1", "richangfulibaoxiang2fx2"},top={"richangfulibaoxiang2_star","richangfulibaoxiang2fx4"}}, 
    spr3={bottom={"richangfulibaoxiang3fx1", "richangfulibaoxiang3fx2"}, top={"richangfulibaoxiang3_star","richangfulibaoxiang3fx4"}}
}

local CustomUtility = Drequire("Editor.CustomUtility")
function integrateDailyRechargeView:initView()
    -- dump("integrateDailyRechargeView:initView+++")
    self.showType = 65
    self.cellImg = {}
    CustomUtility:DoRes(11, true)
    local spec = CCCommonUtilsForLua:call("getPropById", "99041", "k1") --"1;daily_baoxiang1.png|2;baoxiang2.png|3;baoxiang3.png"
    local tbl = string.split(spec, '|')

    if tbl then
        for key, img in pairs(tbl) do
            if img ~= "" then
                local pair = string.split(img,';')
                if pair ~= "" then 
                    self.cellImg[#(self.cellImg)+1] = pair[2]
                end
            end
        end
    end

    self:processData()
    self:refreshView()
    WelfareIntegrateMainController.isIntegrateDailyRechargeClicked = true
    cc.UserDefault:getInstance():setIntegerForKey("IntegrateDailyRechargeClickedTime", getWorldTime())
    self:pushUpdateTipCountMsg()

    local tblRwdList = {}
    local rewardKey = CCCommonUtilsForLua:getPropById("99036", "k1")
    local tbl = string.split(rewardKey, "|")
    for i, data in pairs(tbl) do
        local tmp = string.split(data, ";")
        local itemData = {type = 0}
        itemData.itemId = tmp[1]
        itemData.num = tonumber(tmp[2])
        -- dump(itemData, "item data is: ")
        tblRwdList[#tblRwdList+1]=itemData
    end
    -- 9200714=每日购买任一礼包后可领取
    self.ui:setTableViewDataSource("m_listTableViewRwd", tblRwdList)
    self.ui.m_tipsLbl:setString(getLang("9200714"))
    return true
end

function integrateDailyRechargeView:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateDailyRecharge"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function integrateDailyRechargeView:refreshView()
    -- dump("integrateDailyRechargeView:refreshView+++")
    self.ui.m_pNodePic:removeAllChildren()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local spr,isdefault = getSafeSprite("DailyRechargeBg.png","kingRoad_picBG2.png")
    if isdefault then
        spr:setScale(1.04)
    end
    -- local icon = CCLoadSprite:call("getSF", "DailyRechargeBg.png")
    -- -- getSafeSprite("DailyRechargeBg.png","guangbotiao.png")
    -- -- CCLoadSprite:call("getSF", "DailyRechargeBg.png")
    -- if icon ~= nil then 
    --     spr = CCLoadSprite:call("createSprite","DailyRechargeBg.png")
    -- else
    --     dump("error:daily recharge bg icon is not found+++")
    --     spr = CCLoadSprite:call("createSprite","banner.png")
    -- end
    if spr then
        self.ui.m_pNodePic:addChild(spr)
    end

    self.ui.m_nodeBoxIcon:removeAllChildren()
    local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
    if view then 
        view:setInfoNodePos(-580, 100)
        local icon = "bigSell_guan.png" 
        if self.alreadyBuySomeone or (not LiBaoController.getInstance().firstPaySign) then 
            icon = "bigSell_kai.png"
            view:setCustomLableInfo(getLang("9200218"))
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("9200713")) --9200713=已发放
            self.ui.m_btnGetReward:setEnabled(false)
        else
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("101313")) 
        end
        local spr = CCLoadSprite:call("createSprite", icon)
        view:showOldBtnIcon(false)
        view:setNewBtnBgIcon(spr)
        self.ui.m_nodeBoxIcon:addChild(view, 2)
    end
    
    -- dump(self.showData, "show data+++")
    self.ui:setTableViewDataSource("m_listTableView", self.exchangeList)
end

function integrateDailyRechargeView:onGroupListChange()
    dump("integrateDailyRechargeView:onGroupListChange+++")
    if self:processData() == true then 
        self:refreshView()
    end
end

function integrateDailyRechargeView:processData(   )
    dump("integrateDailyRechargeView:processData+++ "..self.showType)
    self.exchangeList = {}  --礼包数据
    if LiBaoController.getInstance():checkHasGoldItemByShowType(tostring(self.showType)) then
        self.exchangeList = LiBaoController.getInstance():getCurLiBaoMapInLua(tostring(self.showType))
        if #self.exchangeList == 0 then
            dump("exchangeList empty+++")
        end
    else
        dump("no li bao item for type+++:"..self.showType)
    end
    -- dump(self.exchangeList, "exchange List before check+++")

    --礼包中的popup值是固定的100-199,200-299,300-399,分别表示3个礼包
    local popupTbl = {{popup="100", popup_end="199", titleDialog="9200220"}, 
                      {popup="200", popup_end="299",titleDialog="9200221"}, 
                      {popup="300", popup_end="399",titleDialog="9200222"}} 
    local function isLiBaoExisted( popup ,popup_end)
        if #(self.exchangeList) < 1 then 
            return false 
        end
        for k, v in pairs(self.exchangeList) do
            if v.popup and (tonumber(v.popup) >= tonumber(popup)) and (tonumber(v.popup) <= tonumber(popup_end))then 
                -- dump(popup, "li bao item is existed+++")
                return true
            end
        end
        dump(popup, "li bao item not existed+++")
        return false
    end

    for k,v in pairs(popupTbl) do 
        if not isLiBaoExisted(v.popup, v.popup_end) then 
            v.canBuy=false
            self.alreadyBuySomeone = true
            self.exchangeList[#(self.exchangeList)+1] = v
        end
    end

    if #(self.exchangeList) > 0 then 
        local function sortByPopup(a,b)
            return tonumber(a.popup) < tonumber(b.popup)
        end
        table.sort(self.exchangeList, sortByPopup)

        local count = 1
        for k,v in pairs(self.exchangeList) do 
            v.iconImage = self.cellImg[count]
            if v.iconImage == nil then 
                v.iconImage = "baoxiang3.png"
            end

            v.particles = sprTbl["spr"..count]
            if v.particles == nil then 
                v.particles = sprTbl["spr3"]
            end
            count = count + 1
        end
    end
    -- dump(self.exchangeList, "exchangeList after check+++")
    return true
end

function integrateDailyRechargeView:onGetRwdClicked()
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("9200714"))
end

function integrateDailyRechargeView:payFinished()
    -- dump("integrateDailyRechargeView:payFinished+++")
    self.ui.m_btnGetReward:setEnabled(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("9200713")) --9200713=已发放
    self.ui.m_nodeBoxIcon:removeAllChildren()
    local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
    if view then 
        local spr = CCLoadSprite:call("createSprite", "bigSell_kai.png")
        view:setInfoNodePos(-580, 100)
        view:setCustomLableInfo(getLang("9200218"))
        view:showOldBtnIcon(false)
        view:setNewBtnBgIcon(spr)
        self.ui.m_nodeBoxIcon:addChild(view, 2)
    end
end

function integrateDailyRechargeView:onEnter()
    registerScriptObserver(self, self.onGroupListChange, GOLDEXCHANGE_GROUP_LIST_CHANGE)
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end

function integrateDailyRechargeView:onExit()
    unregisterScriptObserver(self, GOLDEXCHANGE_GROUP_LIST_CHANGE)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function integrateDailyRechargeView:onTouchBegan(x, y)
    
    return false
end

function integrateDailyRechargeView:onTouchMoved(x, y)

end

function integrateDailyRechargeView:onTouchEnded(x, y)
  
end

function integrateDailyRechargeView:tableCellTouched(tab, cell)
    
end

return integrateDailyRechargeView

