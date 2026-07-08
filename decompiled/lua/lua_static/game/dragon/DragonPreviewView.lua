DragonPreviewView = class("DragonPreviewView", function()
        return PopupBaseView:create()
    end
)
DragonPreviewView.__index = DragonPreviewView

------------------------------------------ DragonPreviewView Start --------------------------------------------

function DragonPreviewView:create(params)
	local view = DragonPreviewView.new()
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function DragonPreviewView:initView(params)
	if self:init(true, 1) == false then
		MyPrint("DragonPreviewView init error")
    	return false
	end

    CCLoadSprite:call("doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    CCLoadSprite:call("doResourceByCommonIndex", 11, true)
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
	self:setHDPanelFlag(true)
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/DragonPreviewView.ccbi"
    self.m_bIsPad = m_bIsPad
    if self.m_bIsPad then
        ccbiURL = "hdccbi/DragonPreviewView.ccbi"
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("DragonPreviewView loadccb error")
        return false
	end

	self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)

	local addHeight = self:call("getExtendHeight")
    if self.m_bIsPad then
        addHeight = addHeight / 2.4
    end
    self.m_skillNode:setPositionY(self.m_skillNode:getPositionY() - addHeight)
    self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() - addHeight)
    self.m_dragonNode:setPositionY(self.m_dragonNode:getPositionY() - addHeight / 2)
    self.m_bg:setContentSize(CCSize(self.m_bg:getContentSize().width, self.m_bg:getContentSize().height + addHeight))
    self.m_dragonBg:setPositionY(self.m_dragonBg:getPositionY() - addHeight / 2);
    self.m_dragonBg:setPositionY(self.m_dragonBg:getPositionY() + 70);
    self.m_dragonBg:setContentSize(cc.Director:getInstance():getIFWinSize());
    self.m_getBtn:setPositionY(self.m_dragonNode:getPositionY() - 100)

    self.m_dragonNameTxt:setColor(cc.WHITE);
    self.m_powerTxt:setColor(cc.c3b(255,213,98));
    self.m_skillNameTxt:setColor(cc.c3b(65,44,14));
    self.m_skillDescTxt:setColor(cc.c3b(65,44,14));
    self.m_skillUnlockTxt:setColor(cc.RED);

    self.m_baseId = params.baseId
    self.m_itemId = params.itemId
    self.m_fromShare = tonumber(params.fromShare)
    self.m_power = tonumber(params.power)
    self.m_owner = params.owner
    self.m_name = params.name
    self.m_skill = params.skill
    self.m_skillLv = params.skillLv
    self.m_getMethodId = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "egg_id")
    if self.m_getMethodId == "" then
        self.m_getBtn:setVisible(false)
    end
    CCCommonUtilsForLua:call("setButtonTitle", self.m_getBtn, getLang("164950"))
    self.m_descNode:setVisible(false)
    self.m_descArr:setVisible(false)

    self:initDragonModel()
    self:refreshView()
	self.ccbNode = nodeccb
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
    self.ccbNode:registerScriptHandler(onNodeEvent)

	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
	local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")

        MyPrint("DragonPreviewView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
        touchif:comFunc("setTouchEnabled", dic1)
    end

    return true
end

function DragonPreviewView:initDragonModel()
    self.m_dragonNode:removeAllChildren()
    local modelName = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "model")
    local packageName = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "package_name")
    local textureName = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "texture")
    self.m_dragon3dModel = IF3DModelForUI:call("create", modelName, DragonController:call("getDragonTexture"), "daiji", 640)
    self.m_dragon3dModel:call("setTexture", DragonController:call("getDragon3DTexture", packageName, textureName))
    self.m_dragon3dModel:call("UseLight", true)
    local sprite3D = self.m_dragon3dModel:call("GetModel")
    if sprite3D ~= nil then
        sprite3D:call("setRotation3D", cc.vec3(-10,200,0))
    end
    self.m_dragon3dModel:setPosition(cc.p(self.m_dragonNode:getContentSize().width / 2, 0))
    self.m_dragonNode:addChild(self.m_dragon3dModel)

    local cf = CCLoadSprite:call("getSF", "dragonCaveBg.png")
    tolua.cast(self.m_dragonBg, "ccui.Scale9Sprite")
    if cf and self.m_dragonBg  then
        self.m_dragonBg:initWithSpriteFrame(cf)
        self.m_dragonBg:setContentSize(cf:getOriginalSize())
    end
    cf = CCLoadSprite:call("getSF", "dragonShadow.png")
    if cf then
        local shadow = CCLoadSprite:call("createSprite", "dragonShadow.png")
        shadow:setPosition(cc.p(self.m_dragonNode:getContentSize().width / 2, 0))
        self.m_dragonNode:addChild(shadow,-1)
    end

    local head = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "head_icon")..".png"
    cf = CCLoadSprite:call("getSF", head)
    if cf == nil then
        head = "dragon_head1.png"
    end
    local sprHead = CCLoadSprite:createSprite(head)
    self.m_dragonHead:removeAllChildren()
    self.m_dragonHead:addChild(sprHead)

    self.m_particleUp:removeAllChildren();
    self.m_particleDown:removeAllChildren();
    self.m_particleLD:removeAllChildren();
    self.m_particleRD:removeAllChildren();
    for i=0,2 do
        local particle = ParticleController:call("createParticle", "DragonCaveL_"..tostring(i))
        self.m_particleUp:addChild(particle);
    end
  
    for i=0,2 do
        local particle = ParticleController:call("createParticle", "DragonCaveF_"..tostring(i))
        self.m_particleDown:addChild(particle);
    end
  
    local particle1 = ParticleController:call("createParticle", "DragonCaveF_3");
    self.m_particleLD:addChild(particle1);

    local particle1 = ParticleController:call("createParticle", "DragonCaveF_3");
    self.m_particleRD:addChild(particle1);
end

function DragonPreviewView:refreshView()
    self.m_skillTbl = {}
    self.m_skillLvTbl = {}
    self.m_nameTbl = {}
    self.m_descTbl = {}
    MyPrint("DragonPreviewView:refreshView m_fromShare is "..tostring(self.m_fromShare))
    if self.m_fromShare == 1 then
        self.m_powerTxt:setString(getLang("164430", CC_CMDITOA(self.m_power)))
        local name = self.m_name
        name = name.."("..self.m_owner..")"
        self.m_dragonNameTxt:setString(name)
        local level = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "level")
        self.m_lvTxt:setString(tostring(level))

        self.m_skillTbl = string.split(self.m_skill, "|")
        self.m_skillLvTbl = string.split(self.m_skillLv, "|")

        if #self.m_skillLvTbl < #self.m_skillTbl then
            for i=#self.m_skillLvTbl,#self.m_skillTbl do
                self.m_skillLvTbl[i] = 1
            end
        end
    else
        self.m_powerTxt:setString(getLang("164430", "0"))
        local name = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "name")
        self.m_dragonNameTxt:setString(getLang(name))
        self.m_lvTxt:setString("1")

        local skill = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "skill")
        self.m_skillTbl = string.split(skill, "|")

        for i=1,#self.m_skillTbl do
            local initLevel = tonumber(CCCommonUtilsForLua:call("getPropById", self.m_skillTbl[i], "init_lv"))
            self.m_skillLvTbl[i] = initLevel
        end
    end

    dump(self.m_skillTbl, "DragonPreviewView: dump skill table ")
    dump(self.m_skillLvTbl, "DragonPreviewView: dump skill level tabel ")

    local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.m_infoList:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)

        local width = 0
        local i = 0
        for i=1,#self.m_skillTbl do
            local node = createDragonSkillNode({
                    skillId = self.m_skillTbl[i],
                    skillUuid = nil,
                    dragonUuid = nil,
                    lock = false
                })
            local contain = cc.Node:create()
            contain:setContentSize(CCSize(150, 140))
            contain:addChild(node)
            node:setPosition(cc.p(15, 5))
            contain:setPosition(cc.p(width, 0))
            width = width + contain:getContentSize().width

            scrollView:addChild(contain)
        end

        scrollView:setContentSize(CCSize(width,self.m_infoList:getContentSize().height))
        scrollView:setContentOffset(CCPoint(0, 0))
        self.m_infoList:addChild(scrollView);
    end
    scrollView:setTouchEnabled(false)
    self.m_moreNode:setVisible(false)
    if #self.m_skillTbl > 4 then
        scrollView:setTouchEnabled(true)
        self.m_moreNode:setVisible(true)
    end

    for i=1,#self.m_skillTbl do
        local name = CCCommonUtilsForLua:call("getPropById", self.m_skillTbl[i], "name")
        self.m_nameTbl[i] = getLang(name)

        local desc = CCCommonUtilsForLua:call("getPropById", self.m_skillTbl[i], "desc_long")
        local descNum = CCCommonUtilsForLua:call("getPropById", self.m_skillTbl[i], "desc_num")
        local addNum = CCCommonUtilsForLua:call("getPropById", self.m_skillTbl[i], "base_add")
        local descTbl = string.split(descNum, "|")
        local addTbl = string.split(addNum, "|")
        local initLevel = tonumber(CCCommonUtilsForLua:call("getPropById", self.m_skillTbl[i], "init_lv"))

        if #descTbl == #addTbl and #descTbl > 0 then
            for j=1,#descTbl do
            descTbl[j] = tostring(tonumber(descTbl[j]) + (tonumber(self.m_skillLvTbl[i]) - initLevel) * tonumber(addTbl[j]))
            end
        elseif #descTbl > 0 and #addTbl > 0 then
            for j=1,#descTbl do
            descTbl[j] = tostring(tonumber(descTbl[j]) + (tonumber(self.m_skillLvTbl[i]) - initLevel) * tonumber(addTbl[1]))
            end
        end

        self.m_descTbl[i] = getLangWithTable(desc, descTbl)
    end
end

function DragonPreviewView:onEnter()
    UIComponent:call("hideReturnBtn")
    local function onHandleSelect( ref )
        if ref == nil then
            return;
        end

        -- ref = tolua.cast(ref, "CCString")
        local skillId = ref:getCString()
        self:setSkillDesc(skillId)
        MyPrint("DragonPreviewView:onHandleSelect m_selectSkill is "..tostring(skillId))
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onHandleSelect)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "dragon_skill_node_touched")
    MyPrint("HeroSkillView:onEnter registerScriptObserver")
end

function DragonPreviewView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "dragon_skill_node_touched")
end

function DragonPreviewView:onTouchBegan(x, y)
    -- self.m_descNode:setVisible(false)
    -- self.m_descArr:setVisible(false)
end

function DragonPreviewView:onTouchMoved(x, y)
end

function DragonPreviewView:onTouchEnded(x, y)
end

function DragonPreviewView:setSkillDesc(skillId)
    MyPrint("DragonPreviewView:setSkillDesc skillId is "..tostring(skillId))
    local index = -1
    for i=1,#self.m_skillTbl do
        if skillId == self.m_skillTbl[i] then
            index = i
        end
    end
    if index == -1 or index > #self.m_nameTbl or index > #self.m_descTbl then
        return
    end

    self.m_descNode:setVisible(true)
    self.m_descArr:setVisible(false)

    self.m_skillNameTxt:setString(self.m_nameTbl[index])
    self.m_skillDescTxt:setString(self.m_descTbl[index])
    self.m_skillUnlockTxt:setString("")
    self.m_skillDescTxt:setPositionY(self.m_skillUnlockTxt:getPositionY());
    local height = self.m_skillDescTxt:getContentSize().height + 2;
    self.m_skillDescLine:setPositionY(self.m_skillDescTxt:getPositionY() + height);
    self.m_skillNameTxt:setPositionY(self.m_skillDescLine:getPositionY() + 22);
    self.m_skillDescBg:setContentSize(CCSize(self.m_skillDescBg:getContentSize().width, height + 50));
end

function DragonPreviewView:onCloseBtnClick()
    PopupViewController:call("goBackPopupView")
end

function DragonPreviewView:onClickGet()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:addPopupView(ItemGetMethodView:create(self.m_getMethodId))
end

return DragonPreviewView







