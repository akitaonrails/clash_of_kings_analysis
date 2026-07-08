local NCArmyView = class("NCArmyView", PopupBaseView)

function NCArmyView:ctor(armyId, skillArr)
    self.armyId = armyId
    self.skillArr = skillArr
    self.armyInfo = GlobalData:call("getArmyInfoById", self.armyId)

    self.mgr = require("game.NightCity.control.NCArmyController").getInstance()
    Drequire("game.NightCity.church.NCArmyView_ui"):create(self, 1)

    self:initView()
end

function NCArmyView:initView()
    local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "arms",self.armyId, "icon")
    icon = string.join("", icon, ".png")
    local armySp = CCLoadSprite:createSprite(icon)
    armySp:setAnchorPoint(ccp(0.5, 0))
    self.ui.node_armySpr:addChild(armySp)

    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "arms",self.armyId, "name")
    self.ui.txt_armyName:setString(getLang(name))

    for index, data in ipairs(self.skillArr) do
        local key = string.join("", "node_skillSpr", index)
        local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "p6_arms", data.skillId, "icon")
        local iconSp = CCLoadSprite:createSprite(icon .. ".png")
        -- CCCommonUtilsForLua:setSpriteMaxSize(iconSp, 94)
        self.ui[key]:addChild(iconSp)
        self.ui[key]:setScale(1.2)
    end

    local function addLabel(text, fontSize, color3b, posX, posY)
        local label = cc.Label:createWithSystemFont(text, "Helvetica", fontSize)
        label:setColor(color3b)
        label:setAnchorPoint(0,0)
        label:setPosition(ccp(posX, posY))
        self.ui.node_armyPropertyList:addChild(label)
    end

    --添加技能满级图标
	for i = 1, 4 do
		self["maxSpr" .. i] = CCLoadSprite:createSprite("TxtMax.png")
        self["maxSpr" .. i]:setPositionY(- self["maxSpr"..i]:getContentSize().height*0.2)
        self.ui["node_skillSpr" .. i]:addChild(self["maxSpr" .. i])
        self["maxSpr" .. i]:setVisible(false)
	end

    --skillcontent
	local lablePosX = 0	
	local lablePosY = 0	
    local labelText = ""
    local mark = getLang("115831")
	for i = 0, 7 do
		labelText = ""
        if i == 0 then
            local str = self.armyInfo and string.format("%.1f", self.armyInfo:getProperty("power")) or mark
            labelText = string.join("", getLang("105034"), ":", str)
        elseif i == 1 then
            local str = self.armyInfo and self.armyInfo:getProperty("attack") or mark
            labelText = string.join("", getLang("103600"), ":", str)
        elseif i == 2 then
            local str = self.armyInfo and self.armyInfo:getProperty("defence") or mark
            labelText = string.join("", getLang("103601"), ":", str)
        elseif i == 3 then
            local str = self.armyInfo and self.armyInfo:getProperty("health") or mark
            labelText = string.join("", getLang("103605"), ":", str)
        elseif i == 4 then
            local str = self.armyInfo and self.armyInfo:getProperty("speed") or mark
            labelText = string.join("", getLang("103602"), ":", str)
        elseif i == 5 then
            local str = self.armyInfo and math.floor(ArmyController:call("getInstance"):call("getLoad",self.armyInfo)) or mark            
            labelText = string.join("", getLang("103604"), ":", str)
		elseif i == 6 then
            local str = self.armyInfo and math.max(1, self.armyInfo:getProperty("range") / 10) or mark
            labelText = string.join("", getLang("103603"), ":", str)
        elseif i == 7 then
            local str = self.armyInfo and string.format("%.2f",self.armyInfo:getProperty("upkeep")) or mark
            labelText = string.join("", getLang("103606"), ":", str)
		end
		lablePosX = i % 2 * 300
        lablePosY = math.floor(i / 2) * -35
		addLabel(labelText, 18, cc.c3b(206,196,151), lablePosX, lablePosY)
    end
    
    registerTouchHandler(self)

    self:refreshView()
end

function NCArmyView:refreshView()
    for i, data in ipairs(self.skillArr) do
        local skillName = CCCommonUtilsForLua:call("getPropByIdGroup", "p6_arms", data.skillId, "name")
		local skillLv = data.level

		local txt_armySkill = "txt_armySkill" .. i
		self.ui[txt_armySkill]:setString(string.format("Lv.%d %s", skillLv, getLang(skillName)))

        local strenType = self.mgr:getStrenType(data.uuid)
		self["maxSpr" .. i]:setVisible(strenType == StrenType.TopMax)

    end
end

function NCArmyView:onEnter()
    self:setTitleName(getLang("52226987"))
    UIComponent:call("showPopupView", 4)

    registerScriptObserver(self, self.refreshView, "msg.nightcity.skillUp")
end

function NCArmyView:onExit()
    unregisterScriptObserver(self, "msg.nightcity.skillUp")
end

function NCArmyView:onTouchBegan(x, y)
    self.touchSkillIndex = 0
    for index = 1, 4 do
        local bgKey = string.join("", "spr_skillBg", index)
        if isTouchInside(self.ui[bgKey], x, y) then
            self.touchSkillIndex = index
            break
        end
    end

    if self.touchSkillIndex > 0 then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function NCArmyView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    
    local uuid = self.skillArr[self.touchSkillIndex].uuid
    local view = Drequire("game.NightCity.church.NCArmyUpView").new(self.armyId, uuid)
    PopupViewController:addPopupView(view)
end

return NCArmyView