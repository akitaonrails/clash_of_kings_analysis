local SakuraTreeDetailView =
    class(
    "SakuraTreeDetailView",
    function()
        return PopupBaseView:create()
    end
)

SakuraTreeDetailView.__index = SakuraTreeDetailView

function SakuraTreeDetailView:create(param)
    CCLoadSprite:call("loadDynamicResourceByName", "SamuraiShodown_face")
    local view = SakuraTreeDetailView.new()
    Drequire("game.activity.SakuraTree.SakuraTreeDetailView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    else
        return nil
    end
end

function SakuraTreeDetailView:initView(param)
    self.cityIndex = param
    self:sendCmdGetData()
    return true
end

function SakuraTreeDetailView:updateUI()
    self.m_info = SakuraTreeController:getActivityInfo()
    self.m_detailInfo = SakuraTreeController:getDetailInfo()
    self.m_config = self.m_info.config
    -- title
    self:call("setTitleName", getLang("4515009", self.m_detailInfo.name))
    -- 建筑值
    self.m_status = tonumber(self.m_detailInfo.st_ts)
    self.ui.m_desLabel:setString(getLang("165040")) -- 165040=建筑值
    if self.m_status > 1 then
        self.ui.m_desLabel:setString(getLang("4515007") .. ":") -- 能量值
    end
    local maxNum = string.split(self.m_config.k1, "|")
    if self.m_status == 1 then
        local num = tonumber(self.m_detailInfo.st_tsv)
        if tonumber(self.m_detailInfo.st_ts_et) ~= 0 then
            num =
                num +
                math.floor(
                    (getTimeStamp() - tonumber(self.m_detailInfo.st_ts_st)) /
                        (tonumber(self.m_detailInfo.st_ts_et) - tonumber(self.m_detailInfo.st_ts_st)) *
                        maxNum[self.m_status]
                )
        end
        if num > tonumber(maxNum[self.m_status]) then
            num = tonumber(maxNum[self.m_status])
        end
        self.ui.m_numLabel:setString(num .. "/" .. maxNum[self.m_status])
    elseif self.m_status == 2 then
        local num = tonumber(self.m_detailInfo.st_pe)
        if num > tonumber(maxNum[self.m_status]) then
            num = tonumber(maxNum[self.m_status])
        end
        self.ui.m_numLabel:setString(num .. "/" .. maxNum[self.m_status])
    elseif self.m_status == 3 then
        self.ui.m_numLabel:setString(self.m_detailInfo.st_pe)
    end
    --tips
    self.ui.m_tipsLabel:setString(getLang("4515011"))
    --picNode
    local pic = "World_SakuraTree_5.png"
    if self.m_status == 1 or self.m_status == 0 then
        pic = "World_SakuraTree_1.png"
    elseif self.m_status == 2 then
        pic = "World_SakuraTree_3.png"
    end
    local spr = CCLoadSprite:call("createSprite", pic)
    spr:setScale(_tile_width / spr:getContentSize().width)
    spr:setAnchorPoint(cc.p(0, 0))
    spr:setPosition(cc.p(-0.5 * _tile_width, -0.5 * _tile_height))
    self.ui.m_picNode:addChild(spr)
    --tableview
    if self.m_status == 1 then
        local army = self.m_detailInfo.army
        if army and #army > 0 then
            self.ui:setTableViewDataSource("m_listTableView", army)
        end
    elseif self.m_status > 1 then
        local energyList = self.m_detailInfo.energyList
        if energyList and #energyList > 0 then
            self.ui:setTableViewDataSource("m_listTableView", energyList)
        end
    end
end

function SakuraTreeDetailView:sendCmdGetData()
    SakuraTreeController:sakuraActivityInfoCmd()
    SakuraTreeController:sakuraDetailCmd(self.cityIndex)
end

function SakuraTreeDetailView:onEnter()
    local function callback()
        self:updateUI()
    end
    local handler = self:registerHandler(callback)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_SAKURATREE_DETAIL_DATA")
end

function SakuraTreeDetailView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_SAKURATREE_DETAIL_DATA")
end

return SakuraTreeDetailView
