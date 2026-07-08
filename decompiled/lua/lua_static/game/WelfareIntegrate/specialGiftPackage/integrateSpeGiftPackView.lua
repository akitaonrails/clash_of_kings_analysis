

local integrateSpeGiftPackCellSize = CCSize(640, 230)
local integrateSpeGiftPackCell = class("integrateSpeGiftPackCell", function()
    return CCTableViewCell:new()
end)

function integrateSpeGiftPackCell:create(param)
    -- dump(" integrateSpeGiftPackCell is ~~~~~~~ create ~~~")
    --初始化界面
    self:setContentSize(integrateSpeGiftPackCellSize)

    local layer = cc.Layer:create()
    self:addChild(layer)
    layer:setContentSize(integrateSpeGiftPackCellSize)
    -- addTestColor(self)
    local itemData = param.itemData

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
    ccbiURL = "ccbi/integrateSpeGiftPackCell.ccbi"
    local cell1 = CCBReaderLoad(ccbiURL,proxy, self)
    if cell1 == nil then
        print("integrateSpeGiftPackCell loadccb error")
        return false
    end

    self:addChild(cell1)
    self:refresh(param)
    return self
end

function integrateSpeGiftPackCell:refresh(param)
    self.itemData = param.itemData
    self.dataInfo = param.dataInfo
    local data = self.itemData
    local gold_doller = tonumber(data.gold_doller)

    for i=1, 3 do
        self["m_itemInfoNode"..i]:setVisible(false)
    end

    j = 0
    if gold_doller > 0 then
        local baseNode = self["m_itemInfoNode1"]
        baseNode:setVisible(true)
        baseNode:getChildByTag(1):removeAllChildren()
        local colorBgSprite = CCLoadSprite:createSprite("tool_3.png")
        CCCommonUtilsForLua:setSpriteMaxSize(colorBgSprite, 60,true)
        baseNode:getChildByTag(1):addChild(colorBgSprite)
        local goldSprite = CCLoadSprite:createSprite("ui_gold.png")
        goldSprite:setScale(1.2)
        baseNode:getChildByTag(1):addChild(goldSprite)

        baseNode:getChildByTag(2):setString(getLang("101134"))
        baseNode:getChildByTag(3):setString(data.gold_doller)
        j=1
    end

    local itemTbl = {}
    local vector1 = string.split(data.item, "|")
    for i = 1, 3 do
        local nodeIndex = i + j
        if nodeIndex > 3 then

        elseif i > #vector1 then
            
        else
            local baseNode = self["m_itemInfoNode"..nodeIndex]
            baseNode:setVisible(true)
            baseNode:getChildByTag(1):removeAllChildren()

            local vector2 = string.split(vector1[i], ";")
            CCCommonUtilsForLua:createGoodsIcon(vector2[1], baseNode:getChildByTag(1), CCSize(60, 60))

            local name = CCCommonUtilsForLua:getPropById(vector2[1], "name")
            baseNode:getChildByTag(2):setString(getLang(name))
            baseNode:getChildByTag(3):setString(vector2[2])
        end
    end
end




------------------------------------------------------------------------------------
local integrateSpeGiftPackView = class("integrateSpeGiftPackView", function()
    return cc.Layer:create()
end)

function integrateSpeGiftPackView:create(viewSize)
    local view = integrateSpeGiftPackView.new()
    Drequire("game.WelfareIntegrate.specialGiftPackage.integrateSpeGiftPackView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

-- 获取controller数据
local controllerPath = "game.LiBao.SevenDayPayController"
package.loaded[controllerPath] = nil
local controller = require(controllerPath)

function integrateSpeGiftPackView:initView(viewSize)
    -- dump("integrateSpeGiftPackView:initView(viewSize)")
    controller.init()
    self.viewSize = viewSize
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 310, true)
    self:newPageViewFit()

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)

    -- 弹出tips
    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_descNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode

    self.ui.m_rotateNode:setVisible(false)
    self.m_rwdStageIds = {}

    local str = CCCommonUtilsForLua:getPropById("99032", "k4")
    local tbl = string.split(str, ";")
    self.typeFlag = {}
    for _, key in pairs(tbl) do
        local newKey = tonumber(key) + 1
        self.typeFlag[newKey] = true
    end

    self.newPageStep = 0
    self.newPageNeedUpdate = false
    return true
end

function integrateSpeGiftPackView:onTouchBegan(x, y)
    if self.typeFlag[self.m_pageIndex] then
        return self:onNewPageTouchBegan(x, y)
    end
end

function integrateSpeGiftPackView:onTouchMoved(x, y)
    if self.typeFlag[self.m_pageIndex] then
        return self:onNewPageTouchMoved(x, y)
    end
end

function integrateSpeGiftPackView:onTouchEnded(x, y)
    if self.typeFlag[self.m_pageIndex] then
        return self:onNewPageTouchEnded(x, y)
    end
end

function integrateSpeGiftPackView:onNewPageTouchBegan(x, y)
    -- dump(" integrateSpeGiftPackView:onNewPageTouchBegan ~AAAAAAAAAAAAAAAAA")
    if self.curDataInfo then
        if touchInside(self.ui.m_stageListNode, x, y) == true then
            -- 触摸
            self.touch_x = x
            self.touchType = 1
            self.curOffset = self.newTableviewList:getContentOffset().x
            return true
        else
            for i = 1, 10 do
                if touchInside(self.ui["m_node"..i]:getChildByTag(1), x, y) then
                    self.touch_x = x
                    self.touch_y = y
                    self.touchType = 2

                    local id = self.curDataInfo.luckdrawcofig[i].id
                    local rewardData = self.luckDrawData[id]
                    self.descNode:setVisible(true)
                    self.descNode:call("setItemNameAndContent", getLang(rewardData.name, rewardData.num1), getLang(rewardData.description, rewardData.num1, rewardData.num2))
                    local size = self.descNode:getContentSize()
                    local newPos = self.ui.m_descNode:convertToNodeSpace(cc.p(x, y))
                    local winSize = cc.Director:getInstance():getIFWinSize()
                    if newPos.x < size.width *0.5+10 then
                        newPos.x = size.width *0.5+10
                    elseif newPos.x > winSize.width - size.width *0.5-10 then
                        newPos.x = winSize.width - size.width *0.5-10
                    end
                    newPos.y = newPos.y + size.height*0.5+10
                    self.descNode:setPosition(newPos)

                    -- self.descNode:setPositionY(size.height*0.5)
                    -- if i >= 6 and i <= 9 then
                    --     self.descNode:setPositionY(size.height*0.5 + 200)
                    -- end
                    return true
                end
            end
        end

    end
end

function integrateSpeGiftPackView:onNewPageTouchMoved(x, y)
    -- dump(" integrateSpeGiftPackView:onNewPageTouchMoved ~BBBBBBBBBBBBBBBB")
    if self.touchType == 1 then
        if (touchInside(self.ui.m_stageListNode, x, y)) then
            self:newTableViewTouch(x, false)
        else
            -- 触摸结束
            self:newTableViewTouch(x, true)
            self.touchType = 0
        end
    elseif self.touchType == 2 then
        if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 40 then
            self.descNode:setVisible(false)
        end
    end
end

function integrateSpeGiftPackView:onNewPageTouchEnded(x, y)
    -- dump(" integrateSpeGiftPackView:onNewPageTouchEnded ~CCCCCCCCCCCCCCC")
    if self.touchType == 1 then
        -- 触摸结束
        self:newTableViewTouch(x, true)
        self.touchType = 0
    elseif self.touchType == 2 then
        self.descNode:setVisible(false)
    end
end

function integrateSpeGiftPackView:newTableViewTouch(x, isEnd)
    local distance = (x - self.touch_x)/self.nodeScale
    local offX
    -- dump(" distance is: "..tostring(distance).." isEnd is: "..tostring(isEnd))
    if isEnd then
        local offNum = 0;
        local baseNum = 0;
        offNum = (self.curOffset+distance)/self.newTableviewListViewSize.width
        baseNum = math.floor(offNum)
        if distance > 0 then
            if offNum > baseNum + 0.3 then
                baseNum = baseNum + 1
            end
        else
            if offNum > baseNum + 0.7 then
                baseNum = baseNum + 1
            end
        end
        offX = baseNum * self.newTableviewListViewSize.width
    else
        if math.abs(distance) < 10 then
            return
        end
        offX = self.curOffset + distance
    end
    if offX > self.newTableviewListMaxOffset.x then
        offX = self.newTableviewListMaxOffset.x
    end
    if offX < self.newTableviewListMinOffset.x then
        offX = self.newTableviewListMinOffset.x
    end

    self.newTableviewList:setContentOffset(cc.p(offX, 0), isEnd)
    if isEnd then
        local index = math.abs(offX)/self.newTableviewListViewSize.width + 1
        if index > #self.curDataInfo.datas then
            index = #self.curDataInfo.datas
        end
        self:setStageInfoData(index)
    end
end

function integrateSpeGiftPackView:newPageViewFit()
    local contentSize = self.viewSize
    local viewSize = self.ui.m_panelBaseNode:getContentSize()
    local scale = contentSize.height / viewSize.height
    if scale > 1 then
        scale = 1
    end
    self.nodeScale = scale
    self.ui.m_panelBaseNode:setScale(scale)
    self.ui.m_tipsLabel:setString(getLang("9400597"))

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDrawReward, getLang("9400598"))
    self.ui.m_leftTimeLbl:setString(getLang("9400599", 0))
    self.ui.m_leftTimeNum:setVisible(false)

    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_tipsRollNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(kCCScrollViewDirectionHorizontal)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_tipsRollNode:addChild(scrollView)
    self.ui.m_tipsRollNode:setVisible(false)
    scrollView:setTouchEnabled(false)
    local m_rollLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
    m_rollLabel:setAnchorPoint(cc.p(0, 0.5))
    scrollView:addChild(m_rollLabel)
    self.m_rollScrollView = scrollView
    self.ui.m_rollLabel = m_rollLabel

    self.rollinfo = {}
    for i = 1, 3 do    
        self.rollinfo[i] = {}
        self.rollinfo[i].m_rollTime = 0
        self.rollinfo[i].m_rollStartSgin = 0
        self.rollinfo[i].m_labelList = {}
        self.rollinfo[i].m_rollIndex = 0
    end

    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.m_midLineNode:setPositionY(self.ui.m_midLineNode:getPositionY()+136)
    end
    -- local rotNodeHeight = self.ui.m_rotateNode:getContentSize().height
    -- local dis = rotNodeHeight - self.ui.m_panelMidLineNode:getPositionY()
    -- local newPosY = rotNodeHeight - dis*scale
    -- self.ui.m_midLineNode:setPositionY(newPosY)
    -- local offset = self.ui.m_tagNode1:getParent():getPositionY() - newPosY
    -- addWrapSprite(self.ui.m_tagNode1, "Lord_equipment_zhuzi3.png", offset-60)
    -- addWrapSprite(self.ui.m_tagNode2, "Lord_equipment_zhuzi3.png", offset-60)

    --table的背景 适配高度
    -- addWrapSprite(self.ui.m_downWallNode, "activity1_wall.png", newPosY)
    -- local realSize = cc.Director:getInstance():getIFWinSize()
    -- local scaleY_num = realSize.height / 852
    -- self.ui.m_downWallNode:setScale(scaleY_num)
end

function integrateSpeGiftPackView:getDataInfo(page, isInit)
    if self.newPageStep ~= 0 then
        return 
    end
    self.m_pageIndex = page
    controller.get7DayInfoByPage(page, isInit)
end

-- 注册回调
function integrateSpeGiftPackView:registerDayInfoObserver(page)
    local function callBack(ref)
        -- dump("getNotify~~~~~ page is: "..page)
        self:hasGotDayInfo(page)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(callBack)
    local strKey = controller.pageNoticeKey..page
    -- dump(" registerDayInfoObserver ~~~~~~~~~~~~~ page is: "..page)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler, strKey)
end

-- 取到数据的回调
function integrateSpeGiftPackView:hasGotDayInfo(page)
    -- dump(page, "hasGotDayInfo ~~~~~~")
    if self.m_pageIndex ~= page then
     return
    end
    self.curDataInfo = controller.getGoldList(page)
    if not self.curDataInfo then
        return
    end

    if self.typeFlag[page] and self.curDataInfo.luckdrawcofig then
        self:initNewPageView(page)
    end
end

function integrateSpeGiftPackView:initNewPageView(page)
    -- dump(" integrateSpeGiftPackView:initNewPageView ~page is: "..tostring(page))
    self.ui.m_rotateNode:setVisible(true)

    local dataInfo = self.curDataInfo
    local goldList = self.curDataInfo.datas

    -- 上方滚动逻辑
    for key, draw in pairs(self.curDataInfo.drawhistory) do
        local tmp = self.rollinfo[page].m_labelList
        local has = false
        for _, LabelInfo in pairs(tmp) do
            if LabelInfo.id == draw.id 
                and LabelInfo.time == draw.time 
                and LabelInfo.name == draw.name
                then
                has = true
            end
        end

        if not has then
            tmp[#tmp + 1] = draw
        end
    end

    self.newPageStep = 0
    self:initNewPagePanelData()
    self:setNewTable()
end

function integrateSpeGiftPackView:initNewPagePanelData()
    self.ui.m_nodeLight:setVisible(false)
    self.ui.m_leftTimeLbl:setString(getLang("9400599", self.curDataInfo.drawcount)) --剩余抽奖次数
    -- dump("self.curDataInfo.drawcount is: "..self.curDataInfo.drawcount)
    if self.curDataInfo.drawcount == 0 then
        self.ui.m_btnDrawReward:setEnabled(false)
    else
        self.ui.m_btnDrawReward:setEnabled(true)
    end
    local luckDrawData = CCCommonUtilsForLua:getGroupByKey("luck_draw")
    local rewardData = self.curDataInfo.luckdrawcofig
    self.luckDrawData = {}
    for key, value in pairs(luckDrawData) do
        self.luckDrawData[value.id] = value
    end
    -- <ItemSpec id="85050" type="0" buff="505238" rate="100" color="1" name="9400604" description="9400605" icon="wa_a_4" num1="10" num2="20"/>
    -- 奖励信息

    local curTime = getWorldTime()
    for i, reward in pairs(rewardData) do
        -- dump(reward, "reward ["..i.."] is: ")
        local m_picNode = self.ui["m_picNode"..i]
        local baseNode = self.ui["m_node"..i]
        m_picNode:removeAllChildren(true)
        local luckDraw = luckDrawData[reward.id]
        if luckDraw then
            local colorBgSprite = CCLoadSprite:createSprite("tool_"..luckDraw.color..".png")
            CCCommonUtilsForLua:setSpriteMaxSize(colorBgSprite, 108,true)
            m_picNode:addChild(colorBgSprite)
            local goldSprite = CCLoadSprite:createSprite(luckDraw.icon .. ".png")
            CCCommonUtilsForLua:setSpriteMaxSize(goldSprite, 106,true)
            m_picNode:addChild(goldSprite)
            if rewardData.endTime and rewardData.endTime > curTime then
                baseNode:getChildByTag(2):setVisible(true)
                baseNode:getChildByTag(3):setVisible(true)
                local time = format_time(rewardData.endTime - curTime)
                baseNode:getChildByTag(3):setString(time)
            else
                baseNode:getChildByTag(2):setVisible(false)
                baseNode:getChildByTag(3):setVisible(false)
            end
        end
    end
    -- 
end

function integrateSpeGiftPackView:setNewTable()
    -- dump("integrateSpeGiftPackView:setNewTable+++")
    local dataInfo = self.curDataInfo
    local goldList = self.curDataInfo.datas

    if self.newTableviewList then
        self.newTableviewList:resetListByNumChange(#self.curDataInfo.datas)
    else
        local listViewSize = self.ui.m_stageListNode:getContentSize()
        local function createFunc(index)
            local item = integrateSpeGiftPackCell.new()
            return item:create({
                viewSize = listViewSize, 
                itemData = self.curDataInfo.datas[index+1],
            })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.curDataInfo.datas[index+1],
                })
        end

        self.newTableviewList = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionHorizontal,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            -- cellSizeFunc = cellSizeFunc,
            cellNum     = #self.curDataInfo.datas,
            cellSize    = integrateSpeGiftPackCellSize,
        })
        self.ui.m_stageListNode:addChild(self.newTableviewList)
        self.newTableviewListViewSize = listViewSize
        self.newTableviewList:setTouchEnabled(false)
    end

    self.newTableviewListMinOffset = self.newTableviewList:minContainerOffset()
    self.newTableviewListMaxOffset = self.newTableviewList:maxContainerOffset()

    local curstage = tonumber(self.curDataInfo.curstage) + 1
    self:setStageInfoData(curstage, true)
end


function integrateSpeGiftPackView:setStageInfoData(index, isScroll)
    -- dump(" setStageInfoData index is: "..index)
    -- 新版界面当前stage
    self.curNewStageIndex = index
    self.ui.m_stageTimeLabel:setString(getLang(tostring(9000032 + index)))
    local yeqianNode = self.ui.m_pointNode:getChildByTag(8)
    yeqianNode:setPositionX(self.ui.m_pointNode:getChildByTag(index):getPositionX())
    
    if isScroll then
        local offX = 0 - (index-1)*integrateSpeGiftPackCellSize.width
        self.newTableviewList:setContentOffset(cc.p(offX, 0), isEnd)
    end

    local data = self.curDataInfo.datas[index]
    local curstage = tonumber(self.curDataInfo.curstage)

    self.ui.m_normalKeyNode:setPositionY(0)
    self.ui.m_countDownLbl:setVisible(false)
    local btnBuyTitle = ""
    if tonumber(data.stage) == curstage + 1 then
        local countdown = self.curDataInfo.countdown
        if self.curDataInfo.countdown > 0 then
            local timeStr = getLang("9000026")..format_time(self.curDataInfo.countdown) --下档开启：
            self.ui.m_countDownLbl:setVisible(true)
            self.ui.m_countDownLbl:setString(timeStr)
            self.ui.m_countDownLbl:setPositionY(30)
            self.ui.m_normalKeyNode:setPositionY(12)
            self.ui.m_btnBuy:setEnabled(false)
        else
            self.ui.m_btnBuy:setEnabled(true)
        end
        self.ui.m_normalKeyNode:setVisible(true)
    else
        self.ui.m_btnBuy:setEnabled(false)
        if tonumber(data.stage) < curstage + 1 then
            self.ui.m_normalKeyNode:setVisible(false)
            btnBuyTitle = getLang("180015")
        else
            self.ui.m_normalKeyNode:setVisible(true)
        end
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, btnBuyTitle)

    local dollar2 = LuaController:call("getDollarString", data.price, "")
    local dollar = LuaController:call("getDollarString", data.dollar, data.product_id)
    self.ui.m_oldPriceLabel:setString(dollar2)
    self.ui.m_newPriceLabel:setString(dollar)
    local size = self.ui.m_oldPriceLabel:getContentSize()
    local signSize = self.ui.m_oldPriceSign:getContentSize()
    self.ui.m_oldPriceSign:setScaleX(size.width/signSize.width)
end

local countNum = 0
local count = 1
local offset = 1
local countTime = 0
local tmpTager = 0
function integrateSpeGiftPackView:newPageUpdate(dt)
    --dump(dt, "integrateSpeGiftPackView:newPageUpdate+++")
    -- 倒计时更新
    local data = self.curDataInfo.datas[self.curNewStageIndex]
    if not data then
        return;
    end

    local curstage = tonumber(self.curDataInfo.curstage)
    if tonumber(data.stage) == (curstage + 1) then
        if self.curDataInfo.countdown > 0 then
            local timeStr = getLang("9000026")..format_time(self.curDataInfo.countdown) --下档开启：
            self.ui.m_countDownLbl:setVisible(true)
            self.ui.m_countDownLbl:setString(timeStr)
            self.ui.m_normalKeyNode:setPositionY(12)
            self.ui.m_btnBuy:setEnabled(false)
        else
            self.ui.m_btnBuy:setEnabled(true)
            self.ui.m_normalKeyNode:setPositionY(0)
            self.ui.m_countDownLbl:setVisible(false)
        end
    end

    -- 上方滚动通知
    local rollinfo = self.rollinfo[self.m_pageIndex]
    if rollinfo.m_rollStartSgin == 0 then
        rollinfo.m_rollTime = rollinfo.m_rollTime + dt
        self.ui.m_tipsRollNode:setVisible(false)
        if rollinfo.m_rollTime > 4 and rollinfo.m_rollIndex < #rollinfo.m_labelList then
            rollinfo.m_rollIndex = rollinfo.m_rollIndex + 1
            rollinfo.m_rollTime = 0
            rollinfo.m_rollStartSgin = 1
            self.ui.m_tipsRollNode:setVisible(true)
            
            local labelInfo = rollinfo.m_labelList[rollinfo.m_rollIndex]
            local rewardData = self.luckDrawData[labelInfo.id]
            -- local text = "恭喜 <".. labelInfo.alliancename.."> 的 "..labelInfo.rolename.." 获得了"..getLang(rewardData.name)
            local text = getLang("9400596", "<".. labelInfo.alliancename..">"..labelInfo.rolename, getLang(rewardData.name, rewardData.num1))
            rollinfo.text = text
            self.ui.m_rollLabel:setString(text)
            local size = self.ui.m_rollLabel:getContentSize()
            local viewSize = self.m_rollScrollView:getViewSize()
            self.m_rollScrollView:setContentSize(size)
            self.m_rollScrollView:setContentOffset(cc.p(viewSize.width, 0), false)
            self.m_rollScrollView:setContentOffsetInDuration(cc.p(0 - size.width, 0), 10)
        end
    elseif rollinfo.m_rollStartSgin == 1 then
        rollinfo.m_rollTime = rollinfo.m_rollTime + dt
        if rollinfo.m_rollTime >= 10 then
            rollinfo.m_rollTime = 0
            rollinfo.m_rollStartSgin = 0
            self.ui.m_tipsRollNode:setVisible(false)
        end
    end

    -- 时间显示逻辑更新
    local rewardData = self.curDataInfo.luckdrawcofig
    -- 奖励信息
    local curTime = getWorldTime()
    for i, reward in pairs(rewardData) do
        if reward.buff and reward.endTime then
            local baseNode = self.ui["m_node"..i]
            if baseNode then 
                if curTime < reward.endTime then
                    -- dump(" ~~~~~~~ reward.endTime: "..reward.endTime.." curTime is: "..curTime)
                    baseNode:getChildByTag(2):setVisible(true)
                    baseNode:getChildByTag(3):setVisible(true)
                    local time = format_time(reward.endTime - curTime)
                    baseNode:getChildByTag(3):setString(time)
                else
                    baseNode:getChildByTag(2):setVisible(false)
                    baseNode:getChildByTag(3):setVisible(false)
                end
            end
        end
    end

    -- dump("new page stepss"..self.newPageStep.."  curPagePanelIndex:"..self.curPagePanelIndex)
    if self.newPageStep == 0 then
        return
    elseif self.newPageStep == 1 then
        -- 提速
        countNum = countNum + 1
        if countNum > count then
            dump("curPagePanelIndex speed ~~~~~~ 1 to 2 ")
            countNum = 0
            count = count - 1
            self.curPagePanelIndex = self.curPagePanelIndex + 1
            if self.curPagePanelIndex > 10 then
                self.curPagePanelIndex = 1
            end
            if count == 1 then
                self.newPageStep = 2
                countNum = 0
                dump("newPageUpdate step 1 to 2 ")
            end
        end
    elseif self.newPageStep == 2 then
        -- 较高速旋转
        self.curPagePanelIndex = self.curPagePanelIndex + math.random(1, 3)
        if self.curPagePanelIndex > 10 then
            self.curPagePanelIndex = 1
        end
        countNum = countNum + 1

        if countNum > 40 then
            self.newPageStep = 3
            tmpTager = (self.endRewardIndex + 10 - 6)%10
            if tmpTager == 0 then
                tmpTager = 10
            end
            dump("newPageUpdate step 2 to 3 tmpTager is: "..tmpTager.." self.endRewardIndex is: "..tostring(self.endRewardIndex))
        end
    elseif self.newPageStep == 3 then
        -- 运动至目前前6位
        self.curPagePanelIndex = self.curPagePanelIndex + 1
        if self.curPagePanelIndex > 10 then
            self.curPagePanelIndex = 1
        end
        if self.curPagePanelIndex == tmpTager then
            self.newPageStep = 4
            count = 1
            countNum = 0
            dump("newPageUpdate step 3 to 4 ")
        end
    elseif self.newPageStep == 4 then
        countNum = countNum + 1
        if countNum >= count then
            self.curPagePanelIndex = self.curPagePanelIndex + 1
            if self.curPagePanelIndex > 10 then
                self.curPagePanelIndex = 1
            end
            countNum = 0
            count = count + 1
            if count > 6 then
                self.newPageStep = 5
                countTime = 0
                dump("newPageUpdate step 4 to 5 ")
            end
        end
    elseif self.newPageStep == 5 then
        countTime = countTime + dt
        if countTime > 1 then
            self.newPageStep = 6
            countTime = 0
            self.ui.m_nodeLight:setVisible(false)
            self:newPageShowDrawReward()
        end
    elseif self.newPageStep == 6 then
        countTime = countTime + dt
        if countTime > 2 then
            self.newPageStep = 0
            countTime = 0
            self.ui.m_nodeLight:setVisible(false)
            self:initNewPageView(self.m_pageIndex)
        end
    end
    -- dump("after new page stepss"..self.newPageStep.."  curPagePanelIndex:"..self.curPagePanelIndex)
    self.ui.m_nodeLight:setPosition(self.ui["m_node"..self.curPagePanelIndex]:getPosition())
end

function integrateSpeGiftPackView:newPageShowDrawReward()
    local rewardInfo = controller.getDrawReward()
    local luckDraw = self.luckDrawData[rewardInfo.id]
    for key, data in pairs(self.curDataInfo.luckdrawcofig) do
        if rewardInfo.id == data.id then
            if data.buff and rewardInfo.buff and rewardInfo.buff.endTime then
                data.endTime = GlobalDataCtr.changeTime(tonumber(rewardInfo.buff.endTime)/1000)
            end
        end
    end

    if rewardInfo.reward then
        local rwdArr = luaToArray(rewardInfo.reward)    
        PortActController:call("flyReward", rwdArr, true)
        local rwdInfo = RewardController:call("retReward", arr)
        CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)

        for i, item in pairs(rewardInfo.reward) do
            if item.type == "5" then
                GlobalDataCtr.setPlayerGold(item.total, true)
                CCSafeNotificationCenter:call("postNotification", MSG_CITY_RESOURCES_UPDATE)
            end
        end
        return
    end

    local rewardTable = {}
    local tmp = {}
    local icon = cc.Node:create()
    local bgSpr = CCLoadSprite:createSprite("Commond_VIP_12.png")
    icon:addChild(bgSpr)
    bgSpr:setScale(1.25)
    local colorBgSprite = CCLoadSprite:createSprite("tool_"..luckDraw.color..".png")
    CCCommonUtilsForLua:setSpriteMaxSize(colorBgSprite, 108,true)
    icon:addChild(colorBgSprite)
    local goldSprite = CCLoadSprite:createSprite(luckDraw.icon .. ".png")
    CCCommonUtilsForLua:setSpriteMaxSize(goldSprite, 106,true)
    icon:addChild(goldSprite)

    local title = getLang(luckDraw.name, luckDraw.num1)
    local dialog = getLang(luckDraw.description, luckDraw.num1, luckDraw.num2)
    require "game.CommonPopup.NewFunTipsView"
    local view =  NewFunTipsView.create(title, nil, dialog, icon)
    if nil ~= view then
        PopupViewController:call("addPopupView", view)
    end

    self.ui.m_btnDrawReward:setEnabled(true)
end

function integrateSpeGiftPackView:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.05, false)
    self:registerDayInfoObserver(1)
    self:getDataInfo(1)

    local function onBuyFinish(ref)
        YesNoDialog:show(getLang("E100076"), nil)  --E100076=支付成功！
        self:getDataInfo(self.m_pageIndex, true)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onBuyFinish)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler, "SevenDayPayFinish")

    local function onDrawReward(ref)
        self:newPageGetDrawReward(true)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onDrawReward)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler, "SevenDayDrawReward")

    local function onDrawRewardFaild(ref)
        self:newPageGetDrawReward(false)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onDrawRewardFaild)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler, "SevenDayDrawReward1")
end

function integrateSpeGiftPackView:newPageGetDrawReward(result)
    -- dump("draw reward is returned.")
    if not result then
        self.ui.m_btnDrawReward:setEnabled(true)
        return 
    end

    local rewardInfo = controller.getDrawReward()
    local index = -1
    for key, data in pairs(self.curDataInfo.luckdrawcofig) do
        if rewardInfo.id == data.id then
            index = key
        end
    end
    -- dump("integrateSpeGiftPackView:newPageGetDrawReward index is: "..index)
    if index < 0 then
        dump("newPageGetDrawReward has wrong data")
        return
    end
    self.newPageStep = 1
    self.endRewardIndex = index

    self.ui.m_leftTimeLbl:setString(getLang("9400599", self.curDataInfo.drawcount))

    count = 4
    countNum = 0
    self.ui.m_nodeLight:setVisible(true)
    self.curPagePanelIndex = 1
    self.ui.m_nodeLight:setPosition(self.ui["m_node"..1]:getPosition())
end

function integrateSpeGiftPackView:update(dt)
    if not self.curDataInfo then
        return
    end

    if self.curDataInfo.countdown > 0 then
        self.curDataInfo.countdown = self.curDataInfo.countdown - dt
        if self.curDataInfo.countdown < 0 then
            self.curDataInfo.countdown = 0
            self.newPageNeedUpdate = true
        end
    end
    -- 重置时间到了，重新获取数据
    if self.newPageNeedUpdate then
        self.newPageNeedUpdate = false
        controller.get7DayInfoByPage(self.m_pageIndex)
        self.curDataInfo.countdown = -1
    end

    if self.typeFlag[self.m_pageIndex] then
        self:newPageUpdate(dt)
    end
end

function integrateSpeGiftPackView:onExit()
    -- dump("integrateSpeGiftPackView:onExit ~~~~~~~~~")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)

    CCSafeNotificationCenter:call("unregisterScriptObserver", self, controller.pageNoticeKey.."1")
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, controller.pageNoticeKey.."2")
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, controller.pageNoticeKey.."3")

    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "SevenDayPayFinish")
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "SevenDayDrawReward")
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "SevenDayDrawReward1")

    controller.onExit()
end


function integrateSpeGiftPackView:onRewardClick()
    -- dump("reward btn clicked.")
    if self.newPageStep ~= 0 then
        return 
    end
    if self.curDataInfo.drawcount == 0 then
        return
    end

    controller.DrawCommand(self.m_pageIndex)
    self.ui.m_btnDrawReward:setEnabled(false)
end

function integrateSpeGiftPackView:onBuyBtnClick()
    -- dump(" SevenDayPayView:onBuyBtnClick ~~~~~~~~~~~~~~~")
    if self.newPageStep ~= 0 then
        return 
    end

    local data = self.curDataInfo.datas[self.curNewStageIndex]
    if data then
        self.ui.m_btnBuy:setEnabled(false)
        local newData = clone(data)
        newData.id = newData.exchangeid
        local dict = luaTableToDict(newData)
        local goldExchangeItem = GoldExchangeItem:call("create1", dict)
        PayController:call("getInstance"):call("callPayment", goldExchangeItem)
    end
end

return integrateSpeGiftPackView