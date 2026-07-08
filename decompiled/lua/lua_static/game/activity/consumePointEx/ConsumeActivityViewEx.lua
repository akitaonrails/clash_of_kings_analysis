local ConsumeActivityViewEx = class("ConsumeActivityViewEx",
    function()
        return PopupBaseView:create()
    end
)
ConsumeActivityViewEx.__index = ConsumeActivityViewEx

---------------------------信息 Start ---------------------------
local ConsumeActivityInfoCmd = class("ConsumeActivityInfoCmd", LuaCommandBase)
function ConsumeActivityInfoCmd.create()
    local ret = ConsumeActivityInfoCmd.new()
    ret:initWithName("continuedcost.info")
    return ret
end

function ConsumeActivityInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("consumeActivity_info",params)
    return true
end
--------------------------- 信息 End ---------------------------


function ConsumeActivityViewEx:create()
	local view = ConsumeActivityViewEx.new()
	Drequire("game.activity.consumePointEx.ConsumeActivityViewEx_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function ConsumeActivityViewEx:getActId()
    return "57159"
end

function ConsumeActivityViewEx:initView()
    self.m_actId = self:getActId()
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
    local obj = ActivityController:call("getInstance"):call("getActObj", self.m_actId)
    if obj and obj:getProperty("endTime") then
        self.m_endTime = tonumber(obj:getProperty("endTime"))
        local now = LuaController:call("getWorldTime")
        if now >= obj:getProperty("endTime") then
            LuaController:flyHint("","",getLang("102517"))
            return false
        end
    else
        LuaController:flyHint("","",getLang("102517"))
        return false
    end


    local picName
    local act_data = CCCommonUtilsForLua:getPropDictByIdGroup("activity_panel", self.m_actId)
    if not table.isNilOrEmpty(act_data) then
        picName = not string.isNilOrEmpty(act_data.head_png) and act_data.head_png .. ".png"
    end
   
    picName = picName or "BG_leixiao_head.png"
    local spr = CCLoadSprite:call("getSF", picName)
    if spr then 
        spr = CCLoadSprite:call("createSprite",picName)
        spr:setAnchorPoint(0.5,0)
        self.ui.m_showPicNode:addChild(spr)
    else
        spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
        spr:setAnchorPoint(0.5,0)
        self.ui.m_showPicNode:addChild(spr)
    end

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_descNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode
    utils.attachBackFrom(self,self.m_actId)
    self:toggleContentVisible(false)
    return true
end

function ConsumeActivityViewEx:toggleContentVisible(isVisible)
    local content_show = self.m_content_show
    if not content_show then
        local all_chs = self.ui.m_rootNode:getChildren()
        local excepts = {self.ui.m_titleLabel,self.ui.m_closeBtn,self.ui.m_closeBtnSpr,self.ui.m_pScale9Sprite15_}
        content_show = {}
        for _,v in ipairs(all_chs) do
            if v:isVisible() and not table.contains(excepts,v) then
                table.insert(content_show,v)
            end
        end
        
        self.m_content_show = content_show
    end

    for _,v in ipairs(content_show) do
        v:setVisible(isVisible)
    end
end

function ConsumeActivityViewEx:onClickClose()
    self.__close_by_btn__ = true
	PopupViewController:call("removePopupView", self)
end

function ConsumeActivityViewEx:getInfoCmdClass()
    return ConsumeActivityInfoCmd
end

function ConsumeActivityViewEx:getXmlData()
    return CCCommonUtilsForLua:getGroupByKey("continued_cost")
end

function ConsumeActivityViewEx:onEnter()
    registerScriptObserver(self, self.rerestPoinOffset, "ConsumeActivityPointCellEx.reset.point")
	local cmd = self:getInfoCmdClass().create()
    cmd:send()
    local function onRefresh( ref )
        local tbl = dictToLuaTable(ref)
        local xmlData = self:getXmlData()
        if tbl.costType == "1" then
            local refreshTbl = {}
            local reachLv = tonumber(tbl.reachLv) or 0
            local type2 = ActivityController:call("getInstance"):getProperty("continueCostType2") 
            local face_info = tbl.faceInfo
            if string.isNilOrEmpty(face_info) then
                self:offsetY(258)
            end
            for k,v in pairs(xmlData) do
                if tostring(type2) == tostring(v.type2) then
                    local tempTbl = {}
                    tempTbl.rewardMax = v.rewardMax
                    tempTbl.rewardMin = v.rewardMin
                    tempTbl.getLv = tbl.getLv
                    tempTbl.costPoint = tbl.costPoint
                    tempTbl.level = v.level

                    local isGet = tonumber(tempTbl.level) <= reachLv 
                    tempTbl.isGet = isGet
                    for a,b in pairs(tbl.costReward) do
                        if tonumber(b.point) == tonumber(v.rewardMax) then
                            tempTbl.costReward = b
                            break
                        end
                    end
                    table.insert(refreshTbl , tempTbl)
                end
            end
            self:onRefresh(refreshTbl)
        end
        local face_info = tbl.faceInfo
        self:addFaceInfo(face_info)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "consumeActivity_info")

    local function onRefreshGetReward( ref )
        local tbl = dictToLuaTable(ref)
        GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.rewardArray), true)

        if self.m_tableDatabottom then
            for k,v in pairs(self.m_tableDatabottom) do
                v.getLv = v.getLv .. "," .. tbl.getLv
                local isGet = false
                local getLvTable = string.split(v.getLv,",")
                for c,d in pairs(getLvTable) do
                    if tonumber(d) == tonumber(v.level) then
                        isGet = true
                        break
                    end
                end
                v.isGet = isGet
            end

            self:onRefresh(self.m_tableDatabottom)
        end
    end
    local handler2 = t:registerHandler(onRefreshGetReward)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "consumeActivity_get_info")

    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0)
    cc.UserDefault:getInstance():setStringForKey("ACTIVITY_CONSUME", "1")
end

function ConsumeActivityViewEx:onExit()
    unregisterScriptObserver(self, "ConsumeActivityPointCellEx.reset.point")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "consumeActivity_info") 
    CCSafeNotificationCenter:unregisterScriptObserver(self, "consumeActivity_get_info")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    cc.UserDefault:getInstance():setStringForKey("ACTIVITY_CONSUME", "0")
end

function ConsumeActivityViewEx:rerestPoinOffset( data )
    local index = tolua.cast(data,"CCInteger"):getValue()
    self:updateRewardsListOffset(index)
end

function ConsumeActivityViewEx:getTableOffset(index, num)
    local tab = self.ui.m_stepList
    if index == 2 then
        tab = self.ui.m_rewardListNode
    end

    local width = 0
    local height = 0
    for i = 1, num do
        local sizeW, sizeH = self:cellSizeForTable(tab, i-1)
        width = width + sizeW
        height = height + sizeH
    end

    if index == 1 then
        return width
    else
        return height
    end
end

function ConsumeActivityViewEx:checkOffsetRange(tableView)
    local curPos = tableView:getContentOffset()
    local minPos = tableView:minContainerOffset()
    local maxPos = tableView:maxContainerOffset()
    if curPos.x < minPos.x or curPos.y < minPos.y then
       tableView:setContentOffset(minPos)
    end
    if curPos.x > maxPos.x or curPos.y > maxPos.y then
       tableView:setContentOffset(maxPos)
    end
end

function ConsumeActivityViewEx:onRefresh( tbl )
    self:toggleContentVisible(true)
    if tbl[1] and tbl[1].costPoint and tonumber(tbl[1].costPoint) > 0 then
        self.m_costPoint = tonumber(tbl[1].costPoint)
    else
        self.m_costPoint = 0
    end
    -- 中间描述
    self.m_needPoint = 0
    for k,v in pairs(tbl) do
        if self.m_costPoint >= tonumber(v.rewardMin) and self.m_costPoint <= tonumber(v.rewardMax) then
            self.m_needPoint = tonumber(v.rewardMax) - self.m_needPoint
            break
        end
    end
    self.m_needPoint = tonumber(self.m_needPoint) - self.m_costPoint
    local isGetAll = true
    for k,v in pairs(tbl) do
        if not v.isGet then
            isGetAll =false
            break
        end
    end
    local text = ""
    if isGetAll then
        text = getLang("133265")  -- 已全部领奖
    else
        if self.m_needPoint <= 0 then
            text = ""
        else
            text = getLang("140551", CC_CMDITOA(self.m_needPoint)) 
        end
    end
    self.ui.m_shouldBuyLabel:setString(text)
    self.ui.m_hasBuyLabel:setString(getLang("140550" , CC_CMDITOA(self.m_costPoint)))  
    -- self.ui.m_listTitleLabel:setString(getLang("140552"))  
    self.ui.m_titleLabel:setString(getLang("140547"))

    function sortById( a,b )
        return tonumber(a.level) < tonumber(b.level)
    end
    table.sort(tbl,sortById)
    -- 上方点数列表
    self.ui:setTableViewDataSource("m_stepList", tbl)
    local function _touchFunc(beShow, itemData, x, y)
        if beShow then
            self.descNode:setVisible(true)

            local itemId = itemData.value.id
            local name = CCCommonUtilsForLua:getPropById(itemId, "name")
            local content = CCCommonUtilsForLua:getPropById(itemId, "description")
            self.descNode:call("setItemNameAndContent", getLang(name), getLang(content))
            local contentSize = self.descNode:getContentSize()
            self.descNode:setPositionY(y + contentSize.height*0.5)
        else
            self.descNode:setVisible(false)
        end
    end

    self.m_tableDatabottom = {}
    for k,v in pairs(tbl) do
        local tempTbl = {}
        tempTbl.rewardMax = v.rewardMax
        tempTbl.rewardMin = v.rewardMin
        tempTbl.getLv = v.getLv
        tempTbl.costPoint = v.costPoint
        tempTbl.level = v.level
        tempTbl.isGet = v.isGet
        tempTbl.costReward = v.costReward
        table.insert(self.m_tableDatabottom , tempTbl)
        tempTbl.touchFunc = _touchFunc
        tempTbl.parent = self.ui.m_rewardListNode
    end

    function sortByIdAndIsGet(a,b)
        return tonumber(a.level) < tonumber(b.level)
    end
    table.sort( self.m_tableDatabottom, sortByIdAndIsGet )
    -- 下方列表
    self.ui:setTableViewDataSource("m_rewardListNode", self.m_tableDatabottom)


    -- 设定偏移
    local offNum = 0
    for index, data  in pairs(tbl) do
        if data.isGet == false then
            break
        else
            offNum = index
        end
    end
    self.ogrinOffset = self.ui.m_rewardListNode:getContentOffset()

    if offNum > 0 then
        -- 设定上方点数偏移
        if offNum > 1 then
            local offsetWidth = self:getTableOffset(1, offNum - 1)
            local offset = self.ui.m_stepList:getContentOffset()
            self.ui.m_stepList:setContentOffset(cc.p(offset.x - offsetWidth, offset.y))
            self:checkOffsetRange(self.ui.m_stepList)
        end

        local offsetHeight = self:getTableOffset(2, offNum)
        local offset = self.ui.m_rewardListNode:getContentOffset()
        self.ui.m_rewardListNode:setContentOffset(cc.p(offset.x, offset.y + offsetHeight+10))
        self:checkOffsetRange(self.ui.m_rewardListNode)
    end
end

function ConsumeActivityViewEx:updateRewardsListOffset(offNum)
    local offsetHeight = self:getTableOffset(2, offNum)
    local offset = self.ui.m_rewardListNode:getContentOffset()
    self.ui.m_rewardListNode:setContentOffset(cc.p(offset.x, self.ogrinOffset.y + offsetHeight + 10))
    self:checkOffsetRange(self.ui.m_rewardListNode)
end

function ConsumeActivityViewEx:cellSizeForTable(tab, idx)
    if tab == self.ui.m_stepList then
        return 100, 163
    elseif tab == self.ui.m_rewardListNode then
        local num = self.m_tableDatabottom[idx + 1].costReward and (#self.m_tableDatabottom[idx + 1].costReward.reward) or 0
        local rowCount = math.ceil(num/5)
        return 625, 80 * rowCount + 60
    end
end

function ConsumeActivityViewEx:update(dt)
    -- body
    local lastTime = self.m_endTime - getWorldTime()
    if lastTime > 0 then
        self.ui.m_timeLeftLbl:setString(format_time(lastTime))
    else
        -- PopupViewController:call("removePopupView", self)
    end
end

function ConsumeActivityViewEx:onHelpBtnClick()
    local view = TipsView:call("create", getLang("140549"), 0)
    PopupViewController:addPopupView(view)
end

function ConsumeActivityViewEx:addFaceInfo(face_info)
    if face_info and face_info ~= "" then
        local tbl = string.split(face_info, ",")
        if tbl[1] ~= "" then
            local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(tbl[1])
            self.ui.m_animShow:addChild(avatarShow)
            if tbl[2] then
                avatarShow:setPositionX(tonumber(tbl[2]))
            end
            if tbl[3] then
                avatarShow:setPositionY(tonumber(tbl[3]))
            end
            if tbl[4] then
                avatarShow:setScale(tonumber(tbl[4]))
            end
        end
    end
end

function ConsumeActivityViewEx:onClickRankList()
    local _endTime = self.m_endTime
    PopupViewController:call("removePopupView", self)
    local data = {
        titleName = getLang("9450311"),     -- 9450311=累计消耗全服排行榜
        view1 = {
            viewType = 1,  -- 1,排名，2奖励
            viewInfoMsg = "continuedcost.ranking",       -- 拉取消息
            viewHideMsg = "continuedcost.hideking",      -- hide名字消息
            endTime = _endTime,
            btnName = getLang("140477"),
        },
        view2 = {
            viewType = 2,  -- 1,排名，2奖励
            viewInfoMsg = "continuedcost.global.reward",         -- 拉取消息
            btnName = getLang("140041"),
        },
    }
    local view = Drequire("game.rank.ActivityRankListView"):create(data)
    PopupViewController:addPopupInView(view)
end

function ConsumeActivityViewEx:offsetY(offy)
    if self.m_offy == offy or (not self.m_offy and offy == 0) then
        return
    end
    self.m_offy = offy

    local off_nodes = self.m_off_nodes
	if not off_nodes then
        off_nodes = {{self.ui.m_rootNode,1},
        {self.ui.m_closeBtn,-1},{self.ui.m_closeBtnSpr,-1},{self.ui.m_titleLabel,-1},
        {self.ui.m_titleBgspr,-1},{self.ui.m_rewardListNode,-1}}
		self.m_off_nodes = off_nodes

		for _,v in ipairs(off_nodes) do
			v[1].m_origin_y_ = v[1]:getPositionY()
		end
	end

	for _,v in ipairs(off_nodes) do
		v[1]:setPositionY(v[1].m_origin_y_ + v[2] *offy)
    end
    
    local orisize = self.m_tblorisize
    if not orisize then
        orisize = self.ui.m_rewardListNode:getViewSize()
        self.m_tblorisize = orisize
    end

    self.ui.m_rewardListNode:setViewSize(cc.size(orisize.width,orisize.height + offy))
end

return ConsumeActivityViewEx

