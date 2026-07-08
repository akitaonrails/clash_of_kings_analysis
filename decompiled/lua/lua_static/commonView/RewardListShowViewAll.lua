local RewardListShowViewAll = class("RewardListShowViewAll",
    function()
        return PopupBaseView:create()
    end
)
RewardListShowViewAll.__index = RewardListShowViewAll

function RewardListShowViewAll:create(param)
    local view = RewardListShowViewAll.new()
    Drequire("commonView.RewardListShowViewAll_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
end

function RewardListShowViewAll:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_pTableView1", "commonView.RewardListShowCell", 1, 5, "NewbeeCastlePopupCell")
    TableViewSmoker:createView(self.ui, "m_pTableView2", "commonView.RewardListShowCell", 1, 5, "NewbeeCastlePopupCell")
end

function RewardListShowViewAll:initView(param)
    --ipad 适配
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self:setHDPanelFlag(true)
        self.ui.nodeccb:setScale(2)
    end
    self:registerTouchFuncs()

    self.m_fixedId = param.fixedId or ""
    self.m_randomId = param.randomId or ""
    self.m_titleName = param.titleName
    self.m_fixed = param.fixed or {}
    self.m_random = param.random or {}
    self._callBack = param.callBack
    -- Dprint(self.m_randomId,'-------------', self.m_fixedId)
    -- dump(self.m_fixed)
    local btnName = param.btnName or getLang("101274")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, btnName)
    if param.btnGrey then
        self.ui.m_btnOk:setEnabled(false)
    end

    local numList = 0;
    self.m_rewardIds = {}
    self.ui.m_infoBtn:setVisible(false)
    if string.len(self.m_randomId)>0 then
        numList = numList +1
        self:updateView('m_pTableView1', self.m_random)
        self.ui.m_titleLabel:setString(getLang("9200247"))
        table.insert(self.m_rewardIds, self.m_randomId)
    end
    if string.len(self.m_fixedId)>0 then
        numList = numList +1
        if numList == 1 then
            self:updateView('m_pTableView1', self.m_fixed)
            self.ui.m_titleLabel:setString(getLang("670595"))
        else
            self:updateView('m_pTableView2', self.m_fixed)
            self.ui.m_titleLabel2:setString(getLang("670595"))
        end
        table.insert(self.m_rewardIds, self.m_fixedId)
    end
    if numList >= 2 then
        --两个tableview的适配
        self.ui.m_pNodeBig:setVisible(true);
        self.ui.m_nodeTop:setPositionY(self.ui.m_nodeTop:getPositionY()+204);
        self.ui.m_nodeBottom:setPositionY(self.ui.m_nodeBottom:getPositionY()-204);
        self.ui.m_tableNode:setPositionY(self.ui.m_nodeTop:getPositionY()-20);
        self.ui.m_tableNode2:setVisible(true)
        self.ui.m_tableNode2:setPositionY(self.ui.m_tableNode:getPositionY()-self.ui.m_tableNode:getContentSize().height-30);
        self.ui.m_sprBG:setContentSize(cc.size(self.ui.m_sprBG:getContentSize().width, 1000))
    end
    self.m_numList = numList
    
    return true
end

function RewardListShowViewAll:updateView( name, reward )
    -- body
    local data = {}
    for i, info in pairs(reward) do
        data[i] = {}
        data[i].reward = info
        data[i].touchParentNode = self.ui[name]:getParent()
    end
    self.ui:setTableViewDataSource(name, data)

    if CCCommonUtilsForLua:isFunOpenByKey("nightmarket_show_rate") then
        if self.m_random[1] and self.m_random[1].value and self.m_random[1].value.rate then
            self.ui.m_infoBtn:setVisible(true)
        else
            self.ui.m_infoBtn:setVisible(false)
        end
    else
        self.ui.m_infoBtn:setVisible(false)
    end
end

function RewardListShowViewAll:refreshData()
    for i = 1, #self.m_rewardIds do
        local rewardId = self.m_rewardIds[i];
        local rwd = GlobalData:call("getCachedRewardData", rewardId)
        local rwdData = arrayToLuaTable(rwd)
        if rewardId == self.m_randomId then
            self.m_random = rwdData
        else
            self.m_fixed = rwdData
        end
        self:updateView('m_pTableView'..i, rwdData)
    end
end

function RewardListShowViewAll:onEnter()
    -- 获取数据
    registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)

end

function RewardListShowViewAll:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function RewardListShowViewAll:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBG, x, y) then
        self.touchType = 1
    end
    return true
end

function RewardListShowViewAll:onTouchMoved(x, y)

end

function RewardListShowViewAll:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBG, x, y)==false then
        PopupViewController:call("removeLastPopupView")
    end
end

function RewardListShowViewAll:onOkBtnClick()
    if self._callBack then
        self._callBack()
    end
    PopupViewController:call("removeLastPopupView")
end

function RewardListShowViewAll:onInfoBtnClick()
    if #self.m_random > 0 then
        local view = Drequire("game.CommonPopup.RewardListRateView"):create(self.m_random)
        PopupViewController:addPopupView(view)
    end
end
--------------------------------------------- 月卡模块End ---------------------------------------------------------
return RewardListShowViewAll



