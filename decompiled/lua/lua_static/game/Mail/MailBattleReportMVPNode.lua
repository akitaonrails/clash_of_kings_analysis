-- @Author: yanwei
-- @Date: 2020-11-10 17:52:44
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-12 20:48:28
-- 属性MVPNode
local MailBattleReportMVPNode = class("MailBattleReportMVPNode", cc.Node)
function MailBattleReportMVPNode:create(mailInfo, dictData)
    CCLoadSprite:call("loadDynamicResourceByName", "MailOther_face")
    local node = MailBattleReportMVPNode.new()
    CCBLoadFile('NEW_BattleReport2_MVP', node)
    if node:initNode(mailInfo, dictData) then
        return node
    end
end

function MailBattleReportMVPNode:initNode(mailInfo, dictData)
    self.mailInfo = mailInfo
    self.data = dictToLuaTable(dictData)
    self.isAtk = tonumber(self.data.isAtk) == 1
    self:setPositionY(tonumber(self.data.totalH))
    self.prosCellH = 30
    local atkMVP = self.mailInfo:getProperty('atkMvp')
    local defMVP = self.mailInfo:getProperty('defMvp')
    atkMVP = dictToLuaTable(atkMVP)
    defMVP = dictToLuaTable(defMVP)
    if string.isNilOrEmpty(atkMVP.armyId) then
        atkMVP = {}
    end
    if string.isNilOrEmpty(defMVP.armyId) then
        defMVP = {}
    end
    if table.isNilOrEmpty(atkMVP) and table.isNilOrEmpty(defMVP) then
        return false
    end
    self.atkMVP = atkMVP
    self.defMVP = defMVP

    --多语言
    self.m_labelTitle1:setString(getLang('6200018'))--6200018=战斗评价
    -- self.m_labelDesc1:setString(getLang('描述'))
    self.m_labelMaxOut1:setString(getLang('6200019'))--6200019=最佳输出兵种：
    self.m_labelMaxValue1:setString(getLang('6200020'))--6200020=最有价值属性：

    self.m_labelTitle2:setString(getLang('6200018'))
    -- self.m_labelDesc2:setString(getLang('描述'))
    self.m_labelMaxOut2:setString(getLang('6200019'))
    self.m_labelMaxValue2:setString(getLang('6200020'))

    self:setContent()
    return true
end

function MailBattleReportMVPNode:isAttriTypeOK(str, pointType)
	if str == "" or str == "1" then
        return true
	end
	
	local battleType = MailController:call("ParseBattleMailType", pointType)
	for i,v in ipairs(string.split(str, ";") or {}) do
		if atoi(v) == battleType then
			return true
		end
	end
    return false
end

function MailBattleReportMVPNode:isRellyShow(isRelly, rellyshow)
	if isRelly and rellyshow == 2 then
		return false
	end

	return true
end

function MailBattleReportMVPNode:getLordEffectInfo(mvpArray)
    local res = {}
    local results = {}
    for i,v in ipairs(mvpArray) do
        local lordDetailIds = v.lordDetailIds or {}
        res[i] = {}
        results[i] = {}
        for _, vv in ipairs(lordDetailIds) do
            res[i][tostring(vv)] = {id =vv, idx = i}
        end
    end
    local mailInfo = self.mailInfo
    local isAtk = self.isAtk

    local _effectArray
	if isAtk then
		_effectArray = {mailInfo:getProperty("atkWarEffect"), mailInfo:getProperty("dfWarEffect")}
	else
		_effectArray = {mailInfo:getProperty("dfWarEffect"), mailInfo:getProperty("atkWarEffect")}
	end
	local _dataEffect = {}
	for i,v in ipairs(_effectArray or {}) do
		for _,vv in ipairs(arrayToLuaTable(v) or {}) do
			for kkk,vvv in pairs(vv or {}) do
				local _value = tonumber(vvv) or 0
				if _value > 0.0001 or _value < -0.0001 then 
					_dataEffect[kkk] = _dataEffect[kkk] or {}
					if i == 1 then
						_dataEffect[kkk].left = _value
					else
						_dataEffect[kkk].right = _value
					end
				end
			end
		end
	end

    local effectMap = GeneralManager:call("getInstance"):getProperty("GeneralAttMap")
    local pointType = mailInfo:getProperty("pointType")
	local atkHelper = mailInfo:getProperty("atkHelper")
    local defHelper = mailInfo:getProperty("defHelper")
    local isRelly = (atkHelper and atkHelper:count() > 0) or (defHelper and defHelper:count() > 0)
    for k,v in pairs(effectMap or {}) do
        local lordId = tostring(k)
        for i = 1, #res do
            local resOne = res[i][lordId]
            if resOne and v:getProperty("bMail") and self:isAttriTypeOK(v:getProperty("situation"), pointType)
                and self:isRellyShow(isRelly, v:getProperty("rellyshow"))
                then
                
                local bAttack = v:getProperty("bAttack")
                local bDefence = v:getProperty("bDefence")
    
                local effectStr = v:getProperty("effect")
                local valueLeft = 0
                local valueRight = 0
                for _,vv in ipairs(string.split(effectStr, "|") or {}) do
                    local list = string.split(vv, ";")
                    local d = _dataEffect[list[1]]
                    if d then
                        if d.left then
                            if (isAtk and bAttack) or (not isAtk and bDefence) then
                                valueLeft = valueLeft + d.left
                            end
                        end
                        if d.right then
                            if (isAtk and bDefence) or (not isAtk and bAttack) then
                                valueRight = valueRight + d.right
                            end
                        end
                    end
                end
                if resOne.idx == 1 then
                    resOne.value = valueLeft
                else
                    resOne.value = valueRight
                end
                resOne.name = v:getProperty("name")
                resOne.order = v:getProperty("mail_order")
                resOne.type = v:getProperty("show")
                resOne.mark = v:getProperty("buff")
                table.insert(results[resOne.idx], resOne)
            end
        end
    end
    -- dump(res, '-----res')
    -- dump(results, '-----results')
    --排序
    for i, v in ipairs(results) do
        table.sort(v, function(a, b)
            return a.order < b.order
        end)
    end
    return results
end

function MailBattleReportMVPNode:createPros(pros, idx, maxPros)
    --创建属性
    local function createLabel(anchor, color, marquee)
        local SelfLabel = CCLabel
        if marquee then
            SelfLabel = cc.Marquee
        end
        local lbl = SelfLabel:create()
        lbl:setAnchorPoint(anchor)
        if marquee then
            lbl:setFontSize(18)
            lbl:setContentSize(cc.size(260,30))
        else
            lbl:setSystemFontSize(18)
        end
        lbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        lbl:setColor(color)
        return lbl
    end
    local posY = 0
    for i, v in ipairs(pros) do
        local pNode = self['m_proNode'..idx]
        local lbl = createLabel(cc.p(0, 0.5), cc.c3b(84, 46, 4), true)
        lbl:setString(getLang(v.name))
        pNode:addChild(lbl)
        lbl:setPosition(cc.p(-132, posY))

        local _mark = ""
		if v.mark == 1 then
			_mark = "-"
		elseif v.mark == 2 then
			_mark = "+"
		end

		local _type = ""
		if v.type == 0 then
			_type = "%"
		end
        local lblName = lbl
        lbl = createLabel(cc.p(1, 0.5), cc.c3b(127, 35, 29))
        lbl:setString(table.concat({_mark, math.floor(v.value), _type}, ''))
        pNode:addChild(lbl)
        lbl:setPosition(cc.p(132, posY))
        posY = posY-self.prosCellH
        lblName:setContentSize(cc.size(260-lbl:getContentSize().width, 30))
    end
    local bg = self['m_bg'..idx]
    local addHeight = math.max(maxPros-1, 0)*30
    bg:setContentSize(cc.size(bg:getContentSize().width, bg:getContentSize().height+addHeight))
end

function MailBattleReportMVPNode:getMVPDialog( contentIds )
    contentIds = contentIds or {}
    local strTbl = {}
    for i,v in ipairs(contentIds) do
        table.insert(strTbl, getLang(v))
        table.insert(strTbl, ' ')
    end
    return table.concat(strTbl)
end

function MailBattleReportMVPNode:setContent()
    local atkMVP = self.atkMVP
    local defMVP = self.defMVP
    -- dump(atkMVP)
    -- dump(defMVP)
    --test yanwei
    -- atkMVP = {lordDetailIds = {'46371', '46378', '46379'}, armyId = '107009'}
    -- defMVP = {lordDetailIds = {'46378', '46398', '46399'}, armyId = '107000'}

    local mvpArray = {atkMVP, defMVP}
    if not self.isAtk then
        mvpArray = {defMVP, atkMVP}
    end
    local attUser = dictToLuaTable(self.mailInfo:getProperty("attUser"))
    local defUser = dictToLuaTable(self.mailInfo:getProperty("defUser"))
    local userArray = {attUser, defUser}
    if not self.isAtk then
        userArray = {defUser, attUser}
    end

    local prosInfo = self:getLordEffectInfo(mvpArray)
    local maxPros = math.max(#prosInfo[1], #prosInfo[2])
    for i = 1, 2 do
        --设置最佳输出兵种
        local mvpData = mvpArray[i]
        if table.isNilOrEmpty(mvpData) then
            self['m_userNode'..i]:setVisible(false)
        else
            local userData = userArray[i]
            local race = atoi(userData.race)
            local armyId = mvpData.armyId
            local contentIds = mvpData.contentId
            local dialog = self:getMVPDialog(contentIds)
            --描述
            self['m_labelDesc'..i]:setString(dialog)
            --最佳兵种
            local armName = ArmyController:call("getArmyNameById", armyId, race)
            local armIcon = ArmyController:call("getArmyIconById", armyId, race)
            local armLevel = CCCommonUtilsForLua:call("getPropByIdGroup","arms",armyId,"level")
            local armIcon1 = string.format("Roman_%s.png", armLevel)
            local star = tonumber(mvpData.armyStar) or ArmyController:call('getStarlvById', armyId)
            local iconNode = SoldierIconCell:call("create", armIcon, 70, armyId, true, star)
            self["m_armyIcon" .. i]:addChild(iconNode)
            -- 等级
            if string.isNilOrEmpty(armIcon1) then
                self["m_armyName" .. i]:setString(armName)
            else
                local spr = CCLoadSprite:createSprite(armIcon1)
                spr:setPositionY(-30)
                self["m_bgArmyName" .. i]:setVisible(false)
                self["m_armyIcon" .. i]:addChild(spr)
            end
            --杀伤敌方战力值最高的兵种排序
            local showArmyList = mvpData.showArmyList or {}
            self['m_btnArmyRank'..i].sortArmyParams = {showArmyList = showArmyList, race = race}
            --设置最有价值的属性
            local pros = prosInfo[i]
            self:createPros(pros, i, maxPros)
        end
    end
    local addHeight = math.max(maxPros-1, 0)*30
    self.addHeight = addHeight
end

function MailBattleReportMVPNode:onClickArmyRank(pSender)
    -- 点击输出排行
    local sortArmyParams = pSender.sortArmyParams
    local view = Drequire('game.Mail.MailBattleReportMVPOutView'):create(sortArmyParams)
    PopupViewController:addPopupView(view)
end

function MailBattleReportMVPNode:onClickProsRules(  )
    -- 最有价值的属性描述
    --6200037=本场战斗最有潜力属性，是在本场战斗中，再提升哪些属性，可以对战斗效果提升最大。有些属性即使为0，仍然有可能成为最有潜力属性。
    YesNoDialog:call("show", getLang("6200037"))
end

function MailBattleReportMVPNode:getHeight()
    return self:getContentSize().height+self.addHeight
end

return MailBattleReportMVPNode