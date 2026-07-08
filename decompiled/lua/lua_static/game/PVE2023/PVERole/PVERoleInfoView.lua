-- PVE角色信息界面
require("utils.bit64")
local PVERoleInfoView = class("PVERoleInfoView", cc.Layer)
PVERoleInfoView.__index = PVERoleInfoView

function PVERoleInfoView:create(viewsize)
    local view = PVERoleInfoView.new()
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    Drequire("game.PVE2023.PVERole.PVERoleInfoView_ui"):create(view, 0, viewsize)
    if view:initView() then
        return view
    end
    return false
end

function PVERoleInfoView:initView()
    self.uid = PlayerInfoController:getUid()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local name = playerInfo:getProperty("name")
    self.ui.m_lblTitle1:setString(name)
    self.talentConvert = 1
    PVEDataCtl:getPlayerInfoByCmd()
    return true
end

function PVERoleInfoView:onEnter()
    gNotifierCenter:listen("PVERoleInfoView:updateView", self.updateView, self)
    gNotifierCenter:listen("PVERoleInfoView:refreshTalentAdd", self.refreshTalentAdd, self)
    gNotifierCenter:listen("PVERoleInfoView:showTalentAni", self.setHintData, self)

    local function keyBackListener(keyCode, event)
        self:onAndroidKeyBack(keyCode, event)
	end
	self.m_listerner = cc.EventListenerKeyboard:create()
    self.m_listerner:registerScriptHandler(keyBackListener, cc.Handler.EVENT_KEYBOARD_RELEASED)
	cc.Director:getInstance():getEventDispatcher():addEventListenerWithSceneGraphPriority(self.m_listerner, self)
end

function PVERoleInfoView:updateView(tbl)
    self.talentConvert = atoi(tbl.talentConvert)
    PVEDataCtl.tmpTalentAdd = {atk=0,def=0,hp=0}
    self.armyId = tbl.armyId or ""
    local dataInfo = {
        atoi(tbl.baseAtk),
        atoi(tbl.baseDef),
        atoi(tbl.baseHp),
        atoi(tbl.maxToops),
        atoi(tbl.curToops),
        atoi(tbl.hurtToops),
    }
    
    PVEDataCtl:setChangeSoldierCount(atoi(tbl.changeSoldierCount))
    for k=1, 6 do 
        self.ui[string.format("m_lblInfo%d_ext", k)]:setString(CC_CMDITOA(dataInfo[k]))
    end

    self.talent = atoi(tbl.talent)
    self.ui.m_lblLeftTalent:setString(getLang("52630236", self.talent))
    self.ui.m_sprRoleRedPot:setVisible(atoi(tbl.talent) > 0)
    self.ui.m_lblRoleRedPot:setString(atoi(tbl.talent))

    local dialogList = PVEDataCtl:getRoleFightDialogArr()
    for k, v in ipairs(dialogList) do
        v.value = tbl[v.info] or 0
        v.type = 1
    end
    table.sort(dialogList, function (a, b)
        return atoi(a.order) < atoi(b.order)
    end)
    self.dialogList = dialogList
    self.ui:setTableViewDataSource("m_tableView1", dialogList)

    -- local attAddNum,attBaseNum = self:getRealNum(atoi(tbl.attack))
    -- local defAddNum,defBaseNum = self:getRealNum(atoi(tbl.defense))
    -- local hpAddNum,hpBaseNum = self:getRealNum(atoi(tbl.hp))
    self.isSuggest = true
    self.ui.m_btnUpgradeTalent:setEnabled(self.talent > 0)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUpgradeTalent, getLang("52630237"))

    local attNum = tbl.effectOther["6763"] or 0
    local defNum = tbl.effectOther["6764"] or 0
    local hpNum = tbl.effectOther["6765"] or 0

    local dataInfoAdd = {
        math.floor(atoi(tbl.baseAtk)*atoi(attNum)/100),
        math.floor(atoi(tbl.baseDef)*atoi(defNum)/100),
        math.floor(atoi(tbl.baseHp)*atoi(hpNum)/100),
    }

    for k=1, 3 do 
        self.ui[string.format("m_lblInfo%dAdd", k)]:setString("+" .. CC_CMDITOA(dataInfoAdd[k]))
    end
    
    local attributeList = {}
    table.insert(attributeList, {type=2,name="52630148",value=attNum .. "%",valueAdd="+0%",maxTalent=self.talent,root = self,talentConvert=self.talentConvert})
    table.insert(attributeList, {type=2,name="52630149",value=defNum .. "%",valueAdd="+0%",maxTalent=self.talent,root = self,talentConvert=self.talentConvert})
    table.insert(attributeList, {type=2,name="52630150",value=hpNum .. "%",valueAdd="+0%",maxTalent=self.talent,root = self,talentConvert=self.talentConvert})
    for k, v in pairs(tbl.effectOther or {}) do
        if k ~= "6763" and k~= "6764" and k~= "6765" then
            table.insert(attributeList, {
                type = 1,
                name = PveEquipmentMgr.getInstance():getEquipQuery():getAttributeName(k),
                value = v .. "%",
                root = self,
                talentConvert=self.talentConvert,
                info = PveEquipmentMgr.getInstance():getEquipQuery():getAttributeInfo(k),
                num = v,
            })
        end
    end
    self.attributeList = attributeList
    self.ui:setTableViewDataSource("m_tableView2", self.attributeList)
    self:setArmyType(atoi(tbl.armyId))
end

function PVERoleInfoView:getRealNum(num)
    local mask = 0xFFFFFFFF
    local addNum = bit64.band(num, mask) -- 低位
    local baseNum = bit64.rshift(num, 32) -- 高位
    return addNum,baseNum
end

function PVERoleInfoView:refreshTalentAdd(refresh)
    self.attributeList[1].valueAdd = string.format("+%d%%", PVEDataCtl.tmpTalentAdd.atk*self.talentConvert)
    self.attributeList[2].valueAdd = string.format("+%d%%", PVEDataCtl.tmpTalentAdd.def*self.talentConvert)
    self.attributeList[3].valueAdd = string.format("+%d%%", PVEDataCtl.tmpTalentAdd.hp*self.talentConvert)
    local usePoint = PVEDataCtl.tmpTalentAdd.atk + PVEDataCtl.tmpTalentAdd.def + PVEDataCtl.tmpTalentAdd.hp
    self.ui.m_lblLeftTalent:setString(getLang("52630236", self.talent-usePoint))
    if refresh == nil then
        self.ui:setTableViewDataSource("m_tableView2", self.attributeList)
    end
    self.isSuggest = usePoint==0
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUpgradeTalent, self.isSuggest and getLang("52630237") or getLang("52630238"))
end

function PVERoleInfoView:setArmyType(armyId)
    PVEDataCtl:setArmyId(armyId)
    self.armyId = armyId
    local armyType = PVEDataCtl:getArmyTypeById(armyId) 
    for k=1, 4 do
        self.ui["m_sprArmy" .. k]:setVisible(armyType == k)
    end
    local picSpr = PVEDataCtl:getArmyPicById(armyId)
    local sf = utils.getSafeSpriteFrame(picSpr, "PVE_role_troop_1.png")
    self.ui.m_sprRoleArmy:setSpriteFrame(sf)
    local totalTimes = PVEDataCtl:getChooseArmyLevelTotalTimes()
    local useTimes = PVEDataCtl:getChangeSoldierCount()
    self.ui.m_btnChange:setVisible(totalTimes > useTimes)
    

    local now = GlobalData:call("getTimeStamp")
    local time = getDateTime(now,"%Y-%m-%d")
    local showDate = 
    CCUserDefault:sharedUserDefault():getStringForKey(string.format("PVEChangeTroop_%s", self.uid))
    self.ui.m_sprRedPot:setVisible(time ~= showDate)
end

function PVERoleInfoView:onClickBtnChange()
    local now = GlobalData:call("getTimeStamp")
    local time = getDateTime(now,"%Y-%m-%d")
    CCUserDefault:sharedUserDefault():setStringForKey(string.format("PVEChangeTroop_%s", self.uid), time)
    CCUserDefault:sharedUserDefault():flush()
    self.ui.m_sprRedPot:setVisible(false)
    local view = Drequire("game.PVE2023.PVERole.PVEChooseArmyTypeView"):create(self.armyId)
	PopupViewController:addPopupView(view)
end

function PVERoleInfoView:onExit()
    gNotifierCenter:ignoreScope(self)
    cc.Director:getInstance():getEventDispatcher():removeEventListener(self.m_listerner)
end

function PVERoleInfoView:onAndroidKeyBack(keyCode, event)
    if keyCode == cc.KeyCode.KEY_ESCAPE then
        self:removeFromParent()
    end
end

function PVERoleInfoView:onClickBtnClose()
	self:removeFromParent()
end

function PVERoleInfoView:onClickUpgradeTalent()
    if self.isSuggest then
        PVEDataCtl:suggestPlayerTalent(self.armyId, self.talent)
    else
        local confirm = function() 
            PVEDataCtl:addPlayerTalent(PVEDataCtl.tmpTalentAdd)
        end
        YesNoDialog:show(getLang("52630239"), confirm)
    end
end

function PVERoleInfoView:onClickQuit()
    LogController:sendBiEvent("PVEGameUITouch", {tag = "ExitPve"})
	local function confirm()
		GameController:call("showWaitInterface")
		PveEntranceMgr.getInstance():getEntranceCommod():reqExitPve()
		return
	end
	-- 52630066=领主大人，立即回到列王大陆吗？
	YesNoDialog:call("showYesNoFun", getLang("52630066"), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

function PVERoleInfoView:onClickBtnInfo()
	local view = Drequire("game.PVE2023.PVERole.PVERoleFightInfoView"):create(self.dialogList)
    PopupViewController:call("addPopupView", view)
end

function PVERoleInfoView:setHintData(tbl)
    local delayTime = 0
    if tbl.atk > 0 then
        self:runAction(utils.getDelayAction( delayTime, function (  )
            self:createFlyAni({dialogId="52630148", value=tbl.atk})
        end ))
        delayTime = delayTime + 0.2
    end

    if tbl.def > 0 then
        self:runAction(utils.getDelayAction( delayTime, function (  )
            self:createFlyAni({dialogId="52630149", value=tbl.def})
        end ))
        delayTime = delayTime + 0.2
    end

    if tbl.hp > 0 then
        self:runAction(utils.getDelayAction( delayTime, function (  )
            self:createFlyAni({dialogId="52630150", value=tbl.hp})
        end ))
    end
end

function PVERoleInfoView:createHintNode(data)
    local node = cc.Node:create()
    local lbl1 = cc.Label:create()
    lbl1:setString(getLang(data.dialogId))
    lbl1:setColor(cc.WHITE)
    lbl1:setSystemFontSize(20)
    lbl1:setAnchorPoint(cc.p(1,0.5))
    lbl1:setPositionX(-5)
    node:addChild(lbl1)

    local lbl2 = cc.Label:create()
    lbl2:setString(string.format("+%d%%", data.value*self.talentConvert))
    lbl2:setColor(cc.GREEN)
    lbl2:setSystemFontSize(20)
    lbl2:setAnchorPoint(cc.p(0,0.5))
    lbl2:setPositionX(5)
    node:addChild(lbl2)
    return node
end

function PVERoleInfoView:createFlyAni(data)
    local hintNode = self:createHintNode(data)
    self.ui.m_nodeAddTalentAni:addChild(hintNode)
    local scaleTo = cc.ScaleTo:create(0.2, 1.5)
    local pos = cc.p(0, 30)
    local moveTo = cc.MoveTo:create(0.3, pos)
    local cb = function ()
        hintNode:removeFromParent()
    end
    local cf = cc.CallFunc:create(cb)
    local seq = {scaleTo, moveTo, cf}
    hintNode:runAction(cc.Sequence:create(unpack(seq)))
end

return PVERoleInfoView
