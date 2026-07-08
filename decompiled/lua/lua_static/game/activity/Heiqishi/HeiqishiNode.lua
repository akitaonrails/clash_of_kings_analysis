--黑骑士界面
local  HeiqishiCtl = require("game.activity.Heiqishi.HeiqishiCtl").getInstance()
local HeiqishiNode = class("HeiqishiNode", cc.Node)


function  HeiqishiNode:ctor()
   self.curIdx = 1
   self.group = "1"
   self.aliianceRes = {}
   self.isRequest = {}
end

function HeiqishiNode:create(size)
	local view = HeiqishiNode.new()

	Drequire("game.activity.Heiqishi.HeiqishiNode_ui"):create(view, 0,size)
	if view:initNode() then return view end
end

function HeiqishiNode:initNode( ) 
	self.ui.m_tableViewBtn:registerScriptHandler(function(tab, cell) self:tableCellTitleTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
	self.ui.m_tableViewBtn:setDelegate()
 
    return true
end

function HeiqishiNode:onClickBtnSelect()
    local is = self.ui.m_nodeSelect:isVisible()
	self.ui.m_nodeSelect:setVisible(not is)
    local rotation = is ==  true and 0 or 180
    self.ui.m_sprArrow:setRotation(rotation)
end
function HeiqishiNode:onClickBtn()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if not playerInfo:call("isInAlliance") then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
		PopupViewController:call("removeAllPopupView")
    	LuaController:call("openJoinAllianceView")
		return
    end
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    local rank = allianceInfo:getProperty('rank')
    if rank>=4 then
       --二次确认
        local btnData = self.btnDara[self.curIdx]
        local difficult = btnData and tonumber(btnData.difficult) or 1
        local text = getLang("133273",getLang("4249831"))..getLang("53002664",getLang(btnData.name))
        local function confirmFunc()
            HeiqishiCtl:reqStart(difficult)
        end
        local view = YesNoDialog:show(text, confirmFunc)
        YesNoDialog:showCancelButton(view)
        return
    end
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("133031"))
end
function HeiqishiNode:tableCellTitleTouched(tab, cell)
    if cell then
        self:onClickBtnSelect()
        local idx = cell:getIdx() + 1
        if idx == self.curIdx then return end
        local btnDara =  self.btnDara

        if btnDara[self.curIdx] then
            btnDara[self.curIdx].isSelect = false
        end
        self.curIdx = idx
        
        self:refreshTap()
       
    end
end
function HeiqishiNode:setTime()
    local isEnabled = false
    local aActivityInfo = HeiqishiCtl.aActivityInfo
    if table.isNilOrEmpty(aActivityInfo) then
        return 
    end
    local now = getTimeStamp() *1000
    local prevTime =  now - tonumber(aActivityInfo.activityST)
    local gapTime = tonumber(aActivityInfo.activityET) - now
   
    local dialog = ""
    local timeValue = 0
 
    if prevTime <= 0  then
        --活动没开始
        --105804={0}后开始
        dialog = "105804"
        timeValue = -prevTime
    elseif  gapTime > 0 then
        --活动进行中
        --105805={0}后结束
        isEnabled = true
      
        dialog = "105805"
        timeValue = gapTime
    elseif aActivityInfo.nextActivityST and tonumber(aActivityInfo.nextActivityST) - now > 0 then
        --下一轮活动开始时间 
        dialog = "105804"
        timeValue = tonumber(aActivityInfo.nextActivityST) - now
        if not HeiqishiCtl:checkOpen() and isFunOpenByKey("monster_siege_manager_opt") then
            self.ui.m_lbTime:setString(getLang("9461431").."00:00:00")
            self.ui.m_btn:setEnabled(isEnabled)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("103059"))
            return
        end
    end
    local cdTxt = ""
    local btnTxt = "103059"
    local cdTime = tonumber(aActivityInfo.cdEnd or 0) - now 
   
    if not isEnabled  then
        cdTxt = "—"
    elseif cdTime > 0 then
        cdTxt = CC_SECTOA(cdTime/1000)
        if now < tonumber(aActivityInfo.rewardTime or 0) then
            btnTxt = "650193"--开启中
        end
    else
        cdTxt = "00:00"
    end
    self.ui.m_lbCD:setString(getLang("52237005",cdTxt))
   
    self.ui.m_lbTime:setString(getLang("9461431")..getLang(dialog,CC_SECTOA(timeValue/1000)))
    isEnabled = isEnabled and now >= tonumber(aActivityInfo.cdEnd) and tonumber(aActivityInfo.openTimes) < tonumber(aActivityInfo.maxOpenTimes)
    self.ui.m_btn:setEnabled(isEnabled)
   
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang(btnTxt))
end

function HeiqishiNode:refreshUI()
    local aActivityInfo = HeiqishiCtl.aActivityInfo
    if table.isNilOrEmpty(aActivityInfo) then
        return
    end
    
    self.curIdx = aActivityInfo.difficulty == "0" and 1 or  self.curIdx
    self.group = aActivityInfo.groupConfig or "1"
    self:setTime(0)
    local leftTimes = math.max(tonumber(aActivityInfo.maxOpenTimes) - tonumber(aActivityInfo.openTimes),0)
    self.ui.m_lbLeftTimes:setString(getLang("4515005").. leftTimes .."/"..aActivityInfo.maxOpenTimes or 0)
   
  
    self.ui.m_lbScore:setString(getLang("10300010",aActivityInfo.userKill or 0))
    self.ui.m_lbScoreA:setString(getLang("10300011",aActivityInfo.allKill or 0))
   

    self:refreshTap()
end
function HeiqishiNode:refreshTap()
    self.btnData = self:getBtnDatas()
    self:refresnUseRC()
    if table.isNilOrEmpty(self.btnData) then return end

    self.ui.m_lbDifficult:setString(getLang(self.btnDara[self.curIdx].name))
    self.ui:setTableViewDataSource("m_tableViewBtn",self.btnDara)
    --排序
    self:getRewardDataBack()

    self.ui.m_nodePower:removeAllChildren()
    local configs = HeiqishiCtl:getConfigsByGroupDifficult(self.group,self.btnDara[self.curIdx].difficult)
    local power =  configs[1].suggest_power
    local powerDesc = "<s 20><c F79853FF>"..getLang("115837")..getLang("623997").."<c 2E9724FF>"..power
    local contentLabel = IFHyperlinkText:call("create",powerDesc,cc.size(640,0), true, false)
    contentLabel:setAnchorPoint(ccp(0.5,0.5))
    self.ui.m_nodePower:addChild(contentLabel)
   
    local roundTx = ""
    if  HeiqishiCtl.aActivityInfo.round then
        roundTx =  HeiqishiCtl.aActivityInfo.round .."/"..#configs
    else
        roundTx = "—"
    end
    self.ui.m_lbRound:setString(getLang("52666507") .. roundTx)
end
function HeiqishiNode:getRewardDataBack()
    if not self.btnDara then self:getBtnDatas() end
    if table.isNilOrEmpty(self.btnDara) then return end
    local curDifficultyNum = self.btnDara[self.curIdx].difficult
    local rewardConfigs = HeiqishiCtl:getConfigsByGroupDifficult(self.group,curDifficultyNum)
    local list = {}
    local index = -1
    local aActivityInfo = HeiqishiCtl.aActivityInfo
    local userKill = tonumber(aActivityInfo.userKill or 0)
    local allKill = tonumber(aActivityInfo.allKill or 0)
 
    for i,v in ipairs(rewardConfigs) do
        local rewards = GlobalData:call("getCachedRewardData", v.reward)
        local rwdData = arrayToLuaTable(rewards)
        if table.isNilOrEmpty(rwdData) then
           table.insert(list,v.reward)
        end
        if userKill >= tonumber(v.member_kill) and allKill >= tonumber(v.alliance_kill) then
            index = i-1
        end
    end
    aActivityInfo.curPosIdx = index --当前档位
    if #list > 0 and not self.isRequest[self.curIdx] then
        self.isRequest[self.curIdx] = true
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
  
    self.ui:setTableViewDataSource("m_TBReward",rewardConfigs)
    local offestY = self.ui.m_TBReward:getContentOffset().y
    offestY = math.min(0,offestY + 126 * math.max(index,0))
    self.ui.m_TBReward:setContentOffset(ccp(0,offestY))
end
function HeiqishiNode:refresnUseRC()
   if not self.btnData then self:getBtnDatas() end
    if table.isNilOrEmpty(self.btnData) then return end
    local curDifficultyNum = self.btnData[self.curIdx].difficult
    local config = HeiqishiCtl:getConfigsByGroupDifficult(self.group,curDifficultyNum)
    if table.isNilOrEmpty(config) then
        return
    end
    local rcData = string.splitNSep(config[1].useRC,"|;")
    for i=1,4 do
        local info = rcData[i]
        self.ui["m_node"..i]:setVisible(info ~= nil)
        if info then
            local itemId = info[1]
            local need = tonumber(info[2])
            local cnt = 0
            if tonumber(itemId) < 100 then
                --资源
                local pic = CCCommonUtilsForLua:call("getResourceIconByType", tonumber(itemId))
         	    local name = CCCommonUtilsForLua:call("getResourceNameByType", tonumber(itemId))
			   -- cnt = CCCommonUtilsForLua:call("getCurResourceByType", tonumber(itemId)) 
                cnt = tonumber(self.aliianceRes[itemId] or 0)
                self.ui["m_nodeItem"..i]:removeAllChildren()
                local picSp = CCLoadSprite:createSprite(pic)
		        CCCommonUtilsForLua:call("setSpriteMaxSize", picSp, 40, true)
                self.ui["m_nodeItem"..i]:addChild(picSp)
            else
                local itemData = {
                    type = 0,
                    itemId = itemId,
                    num = info[2],
                }
                cnt =  getToolCount(itemId)
                LibaoCommonFunc.createItemInfoShow(itemData, self.ui["m_nodeItem"..i], 40, nil, nil)
                self.ui["m_nodeItem"..i]:getChildByTag(GOODS_BG_TAG):setVisible(false)
            end
           
           
            self.ui["m_lbItem"..i]:setString("x"..need)
            local color = cnt >= need and ccc3(232,213,155) or ccc3(255,0,0)
            self.ui["m_lbItem"..i]:setColor(color)
        end
     
    end
end
function HeiqishiNode:getAllianceRC(params)
    self.aliianceRes = dictToLuaTable(params).res 
    self:refresnUseRC()
end
function HeiqishiNode:onEnter( )
	HeiqishiCtl:reqData()
    Drequire("game.alliance.AllianceCommandHelper").requestAllianceBuilding()
    registerScriptObserver(self, self.getRewardDataBack, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    gNotifierCenter:listen("MSG_HEIQISHI_INFO", self.refreshUI, self)
    if not  self.entry then
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
         self:setTime(dt)
         end, 1, false))
    end
    registerScriptObserver(self, self.getAllianceRC, "al.territory.data.back")
end
function HeiqishiNode:onExit( )
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    gNotifierCenter:ignore("MSG_HEIQISHI_INFO", self.refreshUI, self)
    if  self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    unregisterScriptObserver(self, "al.territory.data.back")
end

function HeiqishiNode:getBtnDatas()
    local btnsData = {}
    local groupConfig = HeiqishiCtl:getConfigsByGroup(self.group)
    if table.isNilOrEmpty(groupConfig) then
        return btnsData
    end

    local arr = {}
    local difficultDialog = {"52512421","139524","169033","2910533","53002628","53002629"}--简单，普通，困难，地狱，炼狱1，炼狱2
    local difficultyStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", HeiqishiCtl:getActId(), "difficultyStr")
    if not string.isNilOrEmpty(difficultyStr) then
        local temp = string.splitNSep(difficultyStr, "|;")
        for k,v in pairs(temp) do
            arr[v[1]] = {difficult=v[1], order=v[2], name=v[3]}
        end
    end
    for k,v in pairs(groupConfig) do
        local orderNum = not table.isNilOrEmpty(arr) and arr[k].order or k
        local name = (not table.isNilOrEmpty(arr) and arr[k].name or difficultDialog[tonumber(k)]) or ""
        table.insert(btnsData,{difficult = k, name = name, order = orderNum})
    end
    table.sort(btnsData,function(a,b)
        return tonumber(a.order) < tonumber(b.order)
      end)
    if btnsData[self.curIdx] then
        btnsData[self.curIdx].isSelect = true
    end
    self.btnDara = btnsData

    return btnsData
end

return HeiqishiNode
