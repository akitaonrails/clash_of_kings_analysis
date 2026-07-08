local Utils = Drequire('game.formationTrain.utils.Utils')

local KillBoxView = class("KillBoxView", cc.Node)

local start_pos = {x=35, y=60, offset=75}
local box_name = {"52689916","52689917","52689918","52689919"}
local box_bgname = {"hui","yin","lan","huang"}

function KillBoxView:create(id, viewSize) 
    CCLoadSprite:call("loadDynamicResourceByName", "KillBox_face")
    local view = KillBoxView.new()
    Drequire("game.WelfareIntegrate.KillBox.KillBoxView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function KillBoxView:initView(id)
    self.ctrl = require("game.WelfareIntegrate.KillBox.KillBoxController").getInstance()

    local act = ActivityController:call("getActObj", tostring(id))
	if act then
		self.ctrl.v_endTime = act:getProperty("endTime") * 1000
	end
    self.m_boxIndex = -1
    self:addSunAni()
    self.ui.m_spPoint:setVisible(not self.ctrl:checkRedPoint())

    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_nodeList:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(false)
    self.ui.m_nodeList:addChild(scrollView)
    self.m_scrollView = scrollView

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOpen, getLang("52689921"))

    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList2, owner = self, direction = cc.SCROLLVIEW_DIRECTION_HORIZONTAL})

    self.m_cellList = {}
    -- self.ctrl:reqInfoData()

    return true
end

function KillBoxView:addSunAni()
    if not self.m_aniSun then
        self.m_aniSun = self:createAnimation("sk_shadibaoxiang_sun.atlas", "shadibaoxiang_sun.json")
        self.ui.m_sunNode:addChild(self.m_aniSun)
    end
    self.m_aniSun:setVisible(true)
    self.m_aniSun:setAnimation(0, "animation", true) 
end

function KillBoxView:reqInfoDataCallback()
    self:updateView()
    self.m_data = self.ctrl:getBoxInfo()
    self:refreshView(self.m_data)
end

function KillBoxView:refreshView(data)
    self.ui.m_lbCount:setString(data.chestCount)
    self.ui.m_spNoBox:setVisible(data.index <= 0)
    self:showBox(data.index)
    self.ui.m_nodeUpgrade:setVisible(data.index > 0 and (not data.canOpen))
    self.ui.m_btnOpen:setVisible(data.canOpen)
    self.ui.m_nodeList2:setVisible(data.index > 0)
    if not self:checkDownload("KillBox_face.plist") then
        return
    end

    if data.index > 0 then
        if #self.m_cellList < data.AllCell then
            local pos = {x=start_pos.x-start_pos.offset, y=start_pos.y}
            if #self.m_cellList > 0 then
                local lbX, lbY = self.m_cellList[#self.m_cellList]:getPosition()
                pos = {x=lbX, y=lbY}
            end
            local count = data.AllCell - #self.m_cellList
            local array_count = #self.m_cellList
            for i = 1, count do
                local index = i + array_count
                local node = Drequire("game.WelfareIntegrate.KillBox.KillBoxPolishCell"):create()
                self.m_scrollView:addChild(node)
                pos.x = pos.x + start_pos.offset
                node:setPosition(cc.p(pos.x, pos.y))
                node:refreshCell(
                    self, 
                    index, 
                    data.currentIndex == index, 
                    index < data.currentIndex, 
                    index > data.initPolishCount, 
                    index - data.initPolishCount <= data.append)
                table.insert(self.m_cellList, node)
            end
        else
            -- for i = #self.m_cellList, data.totalCell + 1, -1 do
            --     local node = self.m_cellList[i]
            --     node:removeFromParent()
            --     table.remove(self.m_cellList, i)
            -- end
            for i, v in ipairs(self.m_cellList) do
                v:refreshCell(
                    self, 
                    i, 
                    data.currentIndex == i, 
                    i < data.currentIndex, 
                    i > data.initPolishCount,
                    i - data.initPolishCount <= data.append)
            end
        end
        -- local width = (#self.m_cellList - 1) * start_pos.offset + start_pos.x * 2
        -- local viewSize = self.ui.m_nodeList:getContentSize()
        -- self.m_scrollView:setContentSize(cc.size(width, viewSize.height))

        -- self:setScrollViewwCurrentPos()

        if self.m_data.canOpen then
            self.ui.m_lbHint:setString("")
        else
            self.ui.m_lbHint:setString(getLang("52689920"))
        end

        self:refreshRewardList(data.index)
    else
        self.ui.m_lbHint:setString(getLang("52689911"))
    end
end

function KillBoxView:updateBoxName(index)
    self.ui.m_lbBoxName:setVisible(index > 0)
    local showNameAni = self.m_boxIndex ~= index
    self.ui.m_nameBgAni:setVisible(index > 0)
    if index <=0 then
        return 
    end
    local boxNamePosY = index == 4 and -2 or 0
    self.ui.m_lbBoxName:setString(getLang(box_name[index]))
    self.ui.m_lbBoxName:setPositionY(boxNamePosY)
    if showNameAni or not self.m_aniNameBg then
        self.ui.m_nameBgAni:removeAllChildren()
        local atlasStr = "sk_shadibaoxiang_title_"..box_bgname[index]..".atlas"
        local jsonStr =  "shadibaoxiang_title_"..box_bgname[index]..".json"
        local aniNameBg = self:createAnimation(atlasStr,jsonStr)
        if not self.m_aniNameBg then
            self.ui.m_nameBgAni:addChild(aniNameBg)
            aniNameBg:setAnimation(0, "animation2loop", true)
        else
            aniNameBg:registerSpineEventHandler(
                function(event) 
                    aniNameBg:setAnimation(0, "animation2loop", true)
                end, spEventType.SP_ANIMATION_COMPLETE)  
            self.ui.m_nameBgAni:addChild(aniNameBg)
            aniNameBg:setAnimation(0, "animation1", false)
        end
        self.m_aniNameBg = aniNameBg
    end
end

function KillBoxView:refreshRewardList(index)
    local reward_id = self.ctrl:getRewardIdByIndex(index)
    self.m_rankList = self.ctrl:getRewardById(reward_id)
    Utils.reloadData(self.m_tableView)
end

function KillBoxView:reqRewardListCallback()
    if self.m_data and self.m_data.index > 0 then
        self:refreshRewardList(self.m_data.index)
    end
end

function KillBoxView:setScrollViewwCurrentPos()
    local offset_x = 0
    for i, v in ipairs(self.m_cellList) do
        if i == 1 then
            offset_x = v:getPositionX()
        end
        if i == self.m_data.currentIndex then
            offset_x = offset_x - v:getPositionX()
        end
    end
    local minX = self.m_scrollView:minContainerOffset().x
    offset_x = math.max(minX, offset_x)
    self.m_scrollView:setContentOffset(CCPoint(offset_x, 0))
end

function KillBoxView:showPolish(index, success)
    if self.m_showPolishCallback then
        self.ui.m_tipBtn:stopAllActions()
        self.m_showPolishCallback()
    end
    local delay = cc.DelayTime:create(0.6)
    local callback = function()
        self.m_showPolishCallback = nil
        self:showBox(index, true)
    end
    self.m_showPolishCallback = callback
    local callfunc = cc.CallFunc:create(callback)
    self.ui.m_tipBtn:runAction(cc.Sequence:create(delay, callfunc))

    if not self.m_aniPolish then
        self.m_aniPolish =  self:createAnimation("sk_shadibaoxiang_damo.atlas", "shadibaoxiang_damo.json")
        self.m_aniPolish:registerSpineEventHandler(
            function(event) 
                self.m_aniPolish:setVisible(false)
                if self.m_data.canOpen then
                    self:showButton()
                end
            end, spEventType.SP_ANIMATION_COMPLETE)  
        self.ui.m_nodeAni:addChild(self.m_aniPolish)
    end
    self.m_aniPolish:setVisible(true)
    if success then
        self.m_aniPolish:setAnimation(0, "ani1_success", false) 
    else
        self.m_aniPolish:setAnimation(0, "ani2_fail", false) 
    end
    self.m_aniBox:setAnimation(0, "2shake", false) 
end

function KillBoxView:showBox(index, isPolish)
    self:updateBoxName(index)
    if self.m_boxIndex ~= index then
        if self.m_aniBox then
            self.m_aniBox:removeFromParent()
            self.m_boxIndex = -1
            self.m_aniBox = nil
        end
        if index > 0 then
            self.m_boxIndex = index
            local ani_index = 5 - index
            self.m_aniBox =  self:createAnimation(string.format("sk_shadibaoxiang_%d_box.atlas", ani_index), string.format("shadibaoxiang_0%d.json", ani_index))
            self.ui.m_nodeAni:addChild(self.m_aniBox, -1)
            if isPolish then
                self.m_aniBox:registerSpineEventHandler(
                    function(event) 
                        self.m_aniBox:setAnimation(0, "1static", true) 
                    end, spEventType.SP_ANIMATION_COMPLETE)
                self.m_aniBox:setAnimation(0, "2shake", false) 
            else
                self.m_aniBox:setAnimation(0, "1static", true) 
            end
            self:refreshRewardList(index)
        end
    else
        if self.m_aniBox then
            self.m_aniBox:setAnimation(0, "1static", true) 
        end
    end
end

function KillBoxView:showOpenBox()
    self.m_aniBox:setAnimation(0, "3open", false) 
end

function KillBoxView:createAnimation(fileName, jsonName)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. fileName
    local json = rootPath .. "skinparticle/" .. jsonName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then         
            return animationObj
        end
    end
    return nil
end

function KillBoxView:checkDownload(fileName)
    --添加界面效果以及动画
    local filePath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/" .. fileName
    return cc.FileUtils:getInstance():isFileExist(filePath)
end

function KillBoxView:onBtnClick(index, isNotGet)
    if isNotGet then
        self:showTaskView()
        return
    end
    if index ~= self.m_data.currentIndex then
        return
    end
    if self.m_data.canOpen then
        return
    end
    if self.m_inPolish then
        return
    end
    self.m_inPolish = true
    self.ctrl:reqPolish()
end

function KillBoxView:reqPolishCallback()
    self.m_inPolish = false
    self.m_data = self.ctrl:getBoxInfo()
    self:showPolish(self.m_data.index, self.m_data.isUpgrade)
    for i, v in ipairs(self.m_cellList) do
        if i == self.m_data.currentIndex then
            v:setCurrent()
        elseif i < self.m_data.currentIndex then
            v:setOpen()
        end
    end
    -- self:setScrollViewwCurrentPos()
end

function KillBoxView:onClickOpen()
    if self.m_inPolish then
        return
    end
    self.m_inPolish = true
    self.ctrl:reqOpenBox()
end

function KillBoxView:reqOpenBoxCallback()
    local name = getLang(box_name[self.m_data.index])
    self.m_data = self.ctrl:getBoxInfo()
    self.m_aniBox:setAnimation(0, "3open", false) 
    -- self.m_aniBox:registerSpineEventHandler(
    --     function(event) 
    --         local rwdData = self.m_data.rewardArr
    --         local view = Drequire("game.CommonPopup.RewardShowAndGetNewView").create(self.m_data.rewardArr, name)
    --         PopupViewController:addPopupView(view)
    --         local function callBack()	
    --             createTableFlyReward(rwdData)
    --             self.m_inPolish = false
    --             if self.ui then
    --                 self:refreshView(self.m_data)
    --             end
    --         end
    --         view:setCalllBack(callBack)
    --     end, spEventType.SP_ANIMATION_COMPLETE) 

    local delay = cc.DelayTime:create(1.4)
    local callback = function()
        local rwdData = self.m_data.rewardArr
        local view = Drequire("game.CommonPopup.RewardShowAndGetNewView").create(self.m_data.rewardArr, name)
        PopupViewController:addPopupView(view)
        local function callBack()	
            createTableFlyReward(rwdData)
            self.m_inPolish = false
            if self.ui then
                self:refreshView(self.m_data)
            end
        end
        view:setCalllBack(callBack)
    end
    local callfunc = cc.CallFunc:create(callback)
    self.ui.m_tipBtn:runAction(cc.Sequence:create(delay, callfunc))
end

function KillBoxView:showButton()
    for i, v in ipairs(self.m_cellList) do
        v:removeAni()
    end
    self.ui.m_nodeUpgrade:setVisible(false)
    self.ui.m_btnOpen:setVisible(true)
    self.ui.m_lbHint:setString("")
end

function KillBoxView:onClickGetChest()
    self:showTaskView(1)
end

function KillBoxView:onClickBigOpen()
    if not self.m_data then
        return
    end

    if self.m_data.index == 0 then
        self:showTaskView()
        return
    end
    self:onBtnClick(self.m_data.currentIndex) 
end

function KillBoxView:showTaskView(_type)
    if not _type then
        _type = self.m_data.chestCount == 0 and 1 or 2
    end
    local view = Drequire("game.WelfareIntegrate.KillBox.KillBoxTaskView"):create(_type)
    PopupViewController:addPopupView(view)
end

function KillBoxView:onEnter()
    registerScriptObserver(self, self.reqInfoDataCallback, "KillBoxController:reqInfoData")
    registerScriptObserver(self, self.reqPolishCallback, "KillBoxController:reqPolish")
    registerScriptObserver(self, self.reqOpenBoxCallback, "KillBoxController:reqOpenBox")
    registerScriptObserver(self, self.reqRewardListCallback, MSG_GET_REWARD_DETAIL_BACK)
    self.ctrl:reqInfoData()
end

function KillBoxView:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
    unregisterScriptObserver(self, "KillBoxController:reqInfoData")
    unregisterScriptObserver(self, "KillBoxController:reqPolish")
    unregisterScriptObserver(self, "KillBoxController:reqOpenBox")

    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

function KillBoxView:updateView()
    if not self.updateStamp then
        return
    end
    -- 剩余时间
    self.v_endTime = (tonumber(self.ctrl.v_endTime) or 2199990000000) / 1000
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        local view = self
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) view:updateStamp() end, 1, false)
    end
end

function KillBoxView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        self.ui.m_labelStamp:setString(getLang("671104")..format_time(_time))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function KillBoxView:onClickTip()
    local data = self.ctrl:getChestsTasks()
    if not data then
        return
    end
    local cfg_1 = self.ctrl:getTaskConfigByDailogId("52689924")
    local cfg_2 = self.ctrl:getTaskConfigByDailogId("52689926")
    local cfg_3 = self.ctrl:getTaskConfigByDailogId("52689925")
	local params = {}
    params.title = getLang("52689910")
    params.info = getLang("52689922", data.targetKillNum, data.target, cfg_1.target_num, cfg_2.target_num, cfg_3.target_num)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
    self.ui.m_spPoint:setVisible(false)
    self.ctrl:saveRedPoint()
end

function KillBoxView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.WelfareIntegrate.KillBox.KillBoxRewardCell"):create()
    end
    cell:refreshCell(self.m_rankList[idx+1], idx)
    return cell
end

function KillBoxView:numberOfCellsInTableView(tab)
    return #self.m_rankList
end

function KillBoxView:cellSizeForTable(tab, idx)
    return 85, 85
end

return KillBoxView