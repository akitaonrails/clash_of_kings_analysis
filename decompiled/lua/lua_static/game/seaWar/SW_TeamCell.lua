--[[ 
	神秘海域-分组信息标题单元格
    @author: Awen
 ]]
local SW_TeamCell = class("SW_TeamCell", function() return cc.Layer:create() end)

function SW_TeamCell:create()
    local view = SW_TeamCell.new()
    Drequire("game.seaWar.SW_TeamCell_ui"):create(view)
    view:initCell()
    return view
end

function SW_TeamCell:initCell()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
end

function SW_TeamCell:refreshCell( data, idx )
    self.data = data
    self.type = atoi(self.data.type)
    self.ui.m_node1:setVisible(self.type == 1)
    self.ui.m_node2:setVisible(self.type == 2)
    self.ui.m_node3:setVisible(self.type == 3)
    self.ui.m_node4:setVisible(self.type == 4)
    self.ui.m_sprSelf:setVisible(false)
    self.ui.m_sprOwn:setVisible(false)

    if self.type == 1 then
        self.ui.m_labelTitle1:setString(self.data.title)
        self.ui.m_arrowSp1:setRotation(self.data.open and 90 or 0)
        self.ui.m_sprSelf:setVisible(self.data.isCurGroup)
    elseif self.type == 2 then
        self:addRewardArr()
        self.ui.m_nodeAni:removeAllChildren()
        for i = 0, 2 do
            local resName = string.format("QueueGlow_%d", i)
            local particle = ParticleController:call("createParticle", resName)
            if particle then
                self.ui.m_nodeAni:addChild(particle)
            end
        end
    elseif self.type == 3 then
        self.ui.m_sprOwn:setVisible(self.data.isCurCell)
        self.ui.m_labelTitle3:setString(self.data.title)
        self.ui.m_arrowSp3:setRotation(self.data.open and 0 or -90)
    elseif self.type == 4 then
        self:setMemberData(1, self.data.memData[1])
        self:setMemberData(2, self.data.memData[2])
    end

    if GlobalDataCtr.checkIsGreenServer() then
		self.ui.m_sprReplace1:setVisible(false)
        self.ui.m_sprReplace2:setVisible(false)
        self.ui.m_sprReplaceBg1:setVisible(false)
        self.ui.m_sprReplaceBg2:setVisible(false)
	end
end

function SW_TeamCell:setMemberData(idx, data)
    local selfSid = utils.getSelfServerId()
    self.ui["m_nodeCty" .. idx]:setVisible(false)
    if not table.isNilOrEmpty(data) then
        self.ui["m_nodeCty" .. idx]:setVisible(true)
        self.ui["m_labelName" .. idx]:setString(getLang("110023", data.sid))
        self.ui["m_labelPower" .. idx]:setString(getLang("155054", CC_CMDITOA(atoi(data.score))))
        self.ui["m_nodeBanner" .. idx]:removeAllChildren()
        local banner = data.country
        if banner == nil or banner == "" then
            banner = "UN"
        end
        if banner == "CN" 
        or banner == "HK" 
        or banner == "TW" 
        or banner == "MO" then
            banner = "COK"
        end
        banner = banner .. ".png"
        local spr = CCLoadSprite:call("createSprite", banner)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 80, true)
        self.ui["m_nodeBanner" .. idx]:addChild(spr)
        self.ui["m_sprOwn" .. idx]:setVisible(selfSid == atoi(data.sid))
        
    end
end

function SW_TeamCell:addRewardArr()
    self.ui.m_nodeRewards:removeAllChildren()
    local tn = utils.getMultiRewardNode(self.data.rewardData,{400,"icon_kuang.png",
        60,75,1,{cc.c3b(255, 255, 255),18} })
    self.ui.m_nodeRewards:addChild(tn)
end

function SW_TeamCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if (self.type == 4 
        and (isTouchInsideVis(self.ui.m_sprReplace1, x, y) 
            or isTouchInsideVis(self.ui.m_sprReplace2, x, y)))
    or (self.type == 2 
        and isTouchInsideVis(self.ui.m_sprKingIcon, x, y))then
            self.m_tt = GlobalData:call("getTimeStamp")
            return true
    end
    return false
end

function SW_TeamCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function SW_TeamCell:onTouchEnded(x, y)
    if self.touchMoved 
    or self.m_tt - GlobalData:call("getTimeStamp") > 0 then
        return 
    end
    if self.type == 4 then
        if not self.swCtrl.canChangeGroup then
            local tips = self.swCtrl.curSub2 ~= "match" and "80000149" or "80000147"
            CCCommonUtilsForLua:call("flyHint", "", "", getLang(tips))
            return
        end
        if GlobalData:call("getPlayerInfo"):getProperty("officer") ~= "216000" then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000148"))
            return
        end
        local tempData = nil
        if touchInside(self.ui.m_sprReplace1, x, y)
        and not table.isNilOrEmpty(self.data.memData[1]) then
            tempData = self.data.memData[1]
        elseif touchInside(self.ui.m_sprReplace2, x, y)
        and  not table.isNilOrEmpty(self.data.memData[2]) then
            tempData = self.data.memData[2]
        end

        local sid = atoi(tempData.sid)
        local groupStr = tempData.groupStr
        local pos = atoi(tempData.pos)
        local lpos = atoi(tempData.lpos)
        local power = atoi(tempData.score)

        local curIndex = self.swCtrl:getGroupIndex(self.swCtrl.curGroup)
        local cellIndex = self.swCtrl:getGroupIndex(groupStr)
        if curIndex <= cellIndex then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("164373"))
        else
            if self.swCtrl.ownCountryPower <= power then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000146"))
            else
                local function confirm()
                    self.swCtrl:reqMathcGroupInfo(groupStr, pos, sid, lpos)
                end
                local cost = self.swCtrl:getChangeGroupCost()
                local costTbl = string.split(cost, "|")
                YesNoDialog:show(getLang(costTbl[1], costTbl[2], costTbl[3]), confirm)
            end
        end
    elseif self.type == 2 then
        local params = {
            type = 1,
            rewardStr = self.data.kingReward
        }
        local view = Drequire("game.seaWar.team.SeaWarTeamRewardView"):create(params)
        PopupViewController:addPopupView(view)
    end
end

return SW_TeamCell