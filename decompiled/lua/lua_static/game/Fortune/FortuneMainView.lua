local FortuneMainView = class("FortuneMainView", PopupBaseView)

local FORTUNE_TYPE = {
    WishingWell = 0,
    AllianceTreasure = 1,
}

function FortuneMainView:create(specUid, pageType)   -- pageType -> FORTUNE_TYPE
    local view = FortuneMainView.new(specUid, pageType)
    self.m_new_fortune_view = CCCommonUtilsForLua:isFunOpenByKey("new_fortune_view")
    if self.m_new_fortune_view then
        Drequire("game.Fortune.FortuneMainView_v2_ui"):create(view, 1)
    else
        Drequire("game.Fortune.FortuneMainView_ui"):create(view, 1)
    end
    if view:initView() then return view end
end

function FortuneMainView:ctor(specUid, pageType)
    self.logList = {}
    self.prayList = {}
    self.specUid = specUid
    self.m_page = pageType or FORTUNE_TYPE.WishingWell
    self.ctrl = require("game.Fortune.FortuneController").getInstance()
end

function FortuneMainView:initView()
    if FunOpenController:isUnlock("alliance_fortune", true) then
        self.ui.m_titleTxt:setString(getLang("5602023"))
        self.ui.m_logTxt:setString(getLang("5602024"))
    
        if self.m_new_fortune_view then
            if self.m_page == FORTUNE_TYPE.WishingWell then
                self:onControlButton1()
            else
                self:onControlButton2()
            end
        end
    
        --reload保留原来的offset
        self.ui.m_listView._saveOriginOffset = true
        self.ctrl:reqFortuneData()
    
        return true
    else
        return false
    end
end

function FortuneMainView:updatePray()
    if self.m_new_fortune_view then
        if self.m_page == FORTUNE_TYPE.WishingWell then
            self.prayList = self.ctrl.prayUserArrayForWishing or {}
        else
            self.prayList = self.ctrl.prayUserArrayForTreasure or {}
        end
    else
        self.prayList = self.ctrl.prayUserArray or {}
    end

    if #self.prayList > 0 then
        self.ui.m_noDataTxt:setVisible(false)
        self.ui:setTableViewDataSource("m_listView", self.prayList)
        --跳到指定玩家
        if self.specUid and self.specUid ~= "" then
            self:jumpToUser()
        end
    else
        if self.m_new_fortune_view then
            self.ui:setTableViewDataSource("m_listView", self.prayList)
        end
        self.ui.m_noDataTxt:setVisible(true)
        --5602006=今天没有领主进入过许愿池，大厅内暂无需要祝福的对象。
        self.ui.m_noDataTxt:setString(getLang("5602006"))
    end
end

function FortuneMainView:updateTime()
    if self.ctrl.cdTime and self.ctrl.cdTime > 0 then
        self.cdTime = self.ctrl.cdTime
        local leftTime = self.cdTime - getTimeStamp()
        if leftTime > 0 then
            self:resetScheduler()
        end
    end
end

function FortuneMainView:onEnterFrame()
    if self.cdTime then
        local leftTime = self.cdTime - getTimeStamp()
        if leftTime >= 0 then
            self.ui.m_timeTxt:setString(getLang("171173", CC_SECTOA(leftTime)))
        else
            self:removeScheduler()
        end
    end
end

function FortuneMainView:resetScheduler()
    self:removeScheduler()
    self:onEnterFrame()
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 1, false)
end

function FortuneMainView:removeScheduler()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function FortuneMainView:jumpToUser()
    local pos = 0
    for index, ally in ipairs(self.prayList) do
        if ally.uid == self.specUid then
            pos = index - 1
            break
        end
    end

    local mindy = self.ui.m_listView:minContainerOffset().y 
    local maxdy = self.ui.m_listView:maxContainerOffset().y 
    local dy = self.ui.m_listView:getContentOffset().y
    dy = dy + pos * 124

    if dy < mindy then dy = mindy end
    if dy > maxdy then dy = maxdy end

    self.ui.m_listView:setContentOffset(ccp(0, dy))
    self.specUid = ""
end

function FortuneMainView:updateLog()
    self.logList = self.ctrl.prayLogArray or {}
    self:refreshLog()
end

function FortuneMainView:refreshLog()
    self.ui.m_logNode:removeAllChildren()

	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_logNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_logNode:addChild(scrollView)

    local cNode = cc.Node:create()
    local height = 0
    local count = sizen(self.logList)
    for index = count, 1, -1 do
        local data = self.logList[index]
        --玩家起名不限制特殊符号 不得不这么处理
        data.strPara1 = string.gsub(data.strPara1, ">", "＞")
        data.strPara1 = string.gsub(data.strPara1, "<", "＜")
        data.strPara2 = string.gsub(data.strPara2, ">", "＞")
        data.strPara2 = string.gsub(data.strPara2, "<", "＜")

        data.strPara1 = string.gsub(data.strPara1, "%%", "％")
        data.strPara1 = string.gsub(data.strPara1, "%%", "％")
        data.strPara2 = string.gsub(data.strPara2, "%%", "％")
        data.strPara2 = string.gsub(data.strPara2, "%%", "％")

        --5602025=太幸运了！{0}的({1})将({2})的{3}祝福成{4}，活动奖励×{5}倍。
        local color1 = "<c " .. getHexRgbaByQuality(atoi(data.intPara1) + 1) .. ">"
        local param1 = getLang(self.ctrl:getFortuneProp(data.intPara1, "name")) .. "<c ffffffff>"
        local param2 = data.strPara1 or ""
        local param3 = data.strPara2 or ""
        local param4 = getLang(self.ctrl:getPrayName(data.type)) .. "<c ffffffff>"
        local color4 = "<c " .. getHexRgbaByQuality(atoi(data.intPara2) + 1) .. ">"
        local param5 = getLang(getColorDialogByQuality(atoi(data.intPara3) + 1)) .. "<c ffffffff>"
        local color5 = "<c " .. getHexRgbaByQuality(atoi(data.intPara3) + 1) .. ">"
        local mutiple = color5 .. data.intPara4 .. "<c ffffffff>"

        local dialog = "5602025"
        if atoi(data.intPara2) == atoi(data.intPara3) then
            dialog = "5602036"
        end
        
        local final = ""
        if atoi(data.subType) == 1 then
            --45005682=欢迎王者归来！祝福之神将{0}的个人运势祝福为{1}，奖励{2}!
            final = "<s 18>" .. getLang4Lua("45005682", param3, color5 .. param5, mutiple)
        else
            final = "<s 18>" .. getLang4Lua(dialog, color1 .. param1, param2, param3, color4 .. param4, color5 .. param5, mutiple)
        end

        local richText = IFHyperlinkText:call("create", final, cc.size(viewSize.width, 0))
        richText:setAnchorPoint(ccp(0, 0))
        richText:setPosition(0, height)
        cNode:addChild(richText)
        height = height + richText:getContentSize().height
    end

    scrollView:setTouchEnabled(height > viewSize.height)
    scrollView:addChild(cNode)
    scrollView:setContentSize(CCSize(viewSize.width, height))
    scrollView:setContentOffset(ccp(0, viewSize.height - height))
end

function FortuneMainView:updateCount()
    local text = getLang("5602029", tostring(self.ctrl.leftPrayCount))
    self.ui.m_countTxt:setString(text)
end

function FortuneMainView:pray4Other(param)
    if param then
        local prayData = dictToLuaTable(param)
        if prayData.uid and prayData.type then
            self.ctrl:pray4Other(prayData.uid, prayData.type,prayData.subType)
        end
    end
end

function FortuneMainView:onEnter()
    registerScriptObserver(self, self.updatePray, "FortuneMainView:updatePray")
    registerScriptObserver(self, self.updateLog, "FortuneMainView:updateLog")
    registerScriptObserver(self, self.updateCount, "FortuneMainView:updateCount")
    registerScriptObserver(self, self.pray4Other, "FortuneMainView:pray4Other")
    registerScriptObserver(self, self.updateTime, "FortuneMainView:updateTime")
    if self.m_new_fortune_view then
        self:resetScheduler()
    end
end

function FortuneMainView:onExit()
    unregisterScriptObserver(self, "FortuneMainView:updatePray")
    unregisterScriptObserver(self, "FortuneMainView:updateLog")
    unregisterScriptObserver(self, "FortuneMainView:updateCount")
    unregisterScriptObserver(self, "FortuneMainView:pray4Other")
    unregisterScriptObserver(self, "FortuneMainView:updateTime")
    if self.m_new_fortune_view then
        self:removeScheduler()
    end
end

function FortuneMainView:onClickTip()
    FaqHelper:call("showSingleFAQ", "45305")
end

function FortuneMainView:onControlButton1()
    self.m_page = FORTUNE_TYPE.WishingWell
    self:updateBtn()
    self:updatePray()
    self.ui.m_listView:setContentOffset(self.ui.m_listView:minContainerOffset())
end

function FortuneMainView:onControlButton2()
    self.m_page = FORTUNE_TYPE.AllianceTreasure
    self:updateBtn()
    self:updatePray()
    self.ui.m_listView:setContentOffset(self.ui.m_listView:minContainerOffset())
end

function FortuneMainView:updateBtn()
    local isWishing = self.m_page == FORTUNE_TYPE.WishingWell
    self.ui.m_tab_grey_1:setVisible(not isWishing)
    self.ui.m_tab_light_1:setVisible(isWishing)
    self.ui.m_tab_btn_1:setEnabled(not isWishing)

    self.ui.m_tab_grey_2:setVisible(isWishing)
    self.ui.m_tab_light_2:setVisible(not isWishing)
    self.ui.m_tab_btn_2:setVisible(isWishing)
end

return FortuneMainView
