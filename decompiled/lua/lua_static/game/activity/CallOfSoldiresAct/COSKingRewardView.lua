local COSKingRewardView = class("COSKingRewardView",function ( )
    return PopupBaseView:create()
end)

function COSKingRewardView:create( params)
    local view = COSKingRewardView.new()
    Drequire("game.activity.CallOfSoldiresAct.COSKingRewardView_ui"):create(view)
    if view:initView(params) then
        return view
    end
end

function COSKingRewardView:initView(params)
    self.ctl = COSDataController.getInstance()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.params = params
    self.m_kingUuid = ""
    self.ui.m_rewardBtn:setEnabled(false)
    self.rewardTime = 0
    self:addParticle()
    return true
end

function COSKingRewardView:onEnter()
    self:refreshView() 
    registerScriptObserver(self,self.refreshView,"compensate.detail")
    if self.entery ~= nil then
        self.entery = nil
    end    
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime(dt)
    end, 1, false))
    	
end

function COSKingRewardView:onExit()
    unregisterScriptObserver(self,"compensate.detail")
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
end

function COSKingRewardView:refreshView()
    if self.params == nil then
        self:call("closeSelf")
    end    
    self.ui.m_rewardBtn:setEnabled(true)
    local tbl = dictToLuaTable(self.params)
    local rewardStr = tbl.reward or ""
    local rewardTbl = string.split(rewardStr,"|")
    self.ui:setTableViewDataSource("m_rewardTbl",rewardTbl)
    self.m_kingUuid = tbl.uuid
    if tbl.rewardTime then
        self.rewardTime = tonumber(tbl.rewardTime)/1000
        self.rewardTime = GlobalData:call("shared"):call("changeTime", self.rewardTime)
    end
    local leaderInfo = tbl.dragLeader
    --头像设置
	local info_pic      = leaderInfo.pic or ""
	local info_picVer   = tonumber(leaderInfo.picVer)
	local info_uid      = leaderInfo.uid or ""
	local info_picfraId = leaderInfo.picfraId or ""
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)
    self.ui.m_nodeHead:removeAllChildren()
    self.ui.m_nodeHead:addChild(headIcon)
    self.ui.m_playerName:setString(leaderInfo.name or "")
    self.ui.m_allianceName:setString(leaderInfo.abbr or "")
end

function COSKingRewardView:onRewardBtnClick()          
    self.ctl:sendGetKingRwdCMD(self.m_kingUuid)    
    -- local dict = CCDictionary:create()
    -- dict:setObject(CCString:create("KingRewardPopUpView"), "name")
    -- LuaController:call("openPopViewInLua", dict)
end

function COSKingRewardView:updateTime(dt)
    local now = getWorldTime()
    local lessTime = self.rewardTime - now
    if lessTime > 0 then     
        self.ui.m_timeTxt:setVisible(true)
        self.ui.m_timeTxt:setString(getLang("108599",CC_SECTOA(lessTime)))
    else
        -- self.ui.m_timeTxt:setString(getLang("170154"))
        -- self.ui.m_timeTxt:setColor(cc.c3b(236,220,170))
        -- self.ui.m_timeTxt:setSystemFontSize(18)
        self.ui.m_timeTxt:setVisible(false)
    end
end

function COSKingRewardView:onTouchBegan( x,y )
    if touchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end
function COSKingRewardView:onTouchMoved( x,y )
    
end
function COSKingRewardView:onTouchEnded( x,y )
    if (not touchInside(self.ui.m_touchLayer, x, y)) and (not self.onTouch) then
        self:call("closeSelf")
    end
end

function COSKingRewardView:addParticle()
    self.ui.m_parNode:removeAllChildren()
    local parTbl = {
        {"dawangguan_1.plist",0,30},
        {"dawangguan_2.plist",0,25},
        {"dawangguan_3.plist",0,0},
        {"dawangguan_4.plist",-90,-5},
        {"dawangguan_5.plist",-86,-5},
        {"dawangguan_6.plist",0,-20},
        {"dawangguan_7.plist",90,-5},
        {"dawangguan_8.plist",86,-5},
    }
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    for k, v in pairs(parTbl) do       
		local plistPath = rootPath .. "skinparticle/" .. v[1]
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setPosition(v[2], v[3])
			self.ui.m_parNode:addChild(particle)
		end
    end
    
end
return COSKingRewardView