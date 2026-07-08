

local AtlantisBossRaidApplyCard = class("AtlantisBossRaidApplyCard", cc.Layer)


function AtlantisBossRaidApplyCard:create(param)
    local view = AtlantisBossRaidApplyCard.new()
    Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidApplyCard_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
end

function AtlantisBossRaidApplyCard:initView(param)
    CCLoadSprite:call("loadDynamicResourceByName", "AtlantisBossRaid_face")
    self.ctl = require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance()
    self.idx = 0
    local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
    
    self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.m_touchLayer:setTouchEnabled(true)
	self.ui.m_touchLayer:setSwallowsTouches(false)

    self.ui.m_anoselectLabel:setString(getLang("52585099")) --52585099=没有玩家选择
    self.ui.m_tnoPlayerLabel:setString(getLang("52585100")) --52585100=点击报名
    self.ui.m_anoPlayerLabel:setString(getLang("52585100"))

    return true
end

function AtlantisBossRaidApplyCard:refreshCell(data, idx)
    self.idx = idx
    if idx == nil then self.idx = 0 end
    self.data = data

    local isT = data.type == "t"
    local hasPlayer = data.name ~= nil
    local isFirst = idx == 0
    local inFight = self.ctl.curRaidState == RAID_STATE.FIGHT

    self.ui.m_tnode:setVisible(isT)
    self.ui.m_anode:setVisible(not isT)
    self.ui.m_tnoPlayer:setVisible( isT and (not hasPlayer) )
    self.ui.m_thasPlayer:setVisible( isT and hasPlayer )
    self.ui.m_ahasPlayer:setVisible( (not isT) and hasPlayer )
    self.ui.m_anoPlayer:setVisible( (not isT) and (not hasPlayer) and isFirst and (not inFight))
    self.ui.m_anoselectPlayer:setVisible( (not isT) and (not hasPlayer) and ((not isFirst) or inFight) )

    if hasPlayer then 
        local iconTag = "icon_Alliance_05.png"
        if tonumber(data.allianceRank) <= 4 then 
            iconTag = "Alliance_R"..data.allianceRank..".png"
        end
        CCLoadSprite:doResourceByCommonIndex(1, true)
        CCLoadSprite:doResourceByCommonIndex(7, true)
        local sf = CCLoadSprite:call("createSprite", iconTag)
        sf:setScale( 0.5 )

        --玩家头像
        local info_pic      = data.pic
	    local info_picVer   = data.picver
	    local info_uid      = data.uid
        local info_picfraId = data.picfraId
        -- local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 90)
        local headIcon = CCCommonUtilsForLua:makeRolePortrait(info_pic)
        -- headIcon:setAnchorPoint(ccp(0.5, 0))

        if isT then 
            self.ui.m_trlevel:removeAllChildren()
            self.ui.m_trlevel:addChild(sf)
            self.ui.m_tplayername:setString(data.name)
            self.ui.m_tattackPower:setString(self:formatNum(tonumber(data.power)))
            self.ui.m_tplayerAvatar:removeAllChildren()
            headIcon:setScale(0.4)
            self.ui.m_tplayerAvatar:addChild(headIcon)
        else
            self.ui.m_arlevel:removeAllChildren()
            self.ui.m_arlevel:addChild(sf)
            self.ui. m_aplayername:setString(data.name)
            self.ui.m_aattackPower:setString(self:formatNum(tonumber(data.power)))
            self.ui.m_aplayerAvatar:removeAllChildren()
            headIcon:setScale(0.3)
            self.ui.m_aplayerAvatar:addChild(headIcon)
        end
    end

end

function AtlantisBossRaidApplyCard:onClick()
    -- --dump(self.data)
    -- --dump(self.idx)
    if (self.data ==nil or self.data.name == nil) and self.idx~=0 then return end
    --卡片点击处理
    if self.data == nil or self.data.name == nil then 
        --判断一下这个玩家是自己 和 当前玩家的权限， 决定是否将玩家下阵
        -- self.ctl:addApply(self.ui.m_roleTag:isVisible())
        self.ctl:addApply(self.ui.m_tnode:isVisible())
        return
    end
    --上阵处理
    self.ctl:rmApplay(self.data.uid)
end

function AtlantisBossRaidApplyCard:onTouchBegan( x, y )
    self.touchPoint = nil
    if isTouchInside(self.ui.m_touchLayer, x, y) then 
        self.touchPoint = ccp(x, y)
        return true
    end
	return true
end

function AtlantisBossRaidApplyCard:onTouchEnded( x, y )
    if self.touchPoint == nil then return end
	if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        return 
    end
	self:onClick()
end

function AtlantisBossRaidApplyCard:formatNum( numTmp )
    
    local resultNum = numTmp
    if type(numTmp) == "number" then
        local inter, point = math.modf(numTmp)

        local strNum = tostring(inter)
        local newStr = ""
        local numLen = string.len( strNum )
        local count = 0
        for i = numLen, 1, -1 do
            if count % 3 == 0 and count ~= 0  then
                newStr = string.format("%s,%s",string.sub( strNum,i,i),newStr) 
            else
                newStr = string.format("%s%s",string.sub( strNum,i,i),newStr) 
            end
            count = count + 1
        end

        if point > 0 then
            --@desc 存在小数点，
            local strPoint = string.format( "%.2f", point )
            resultNum = string.format("%s%s",newStr,string.sub( strPoint,2, string.len( strPoint ))) 
        else
            resultNum = newStr
        end
    end
    
    return resultNum
end

return AtlantisBossRaidApplyCard