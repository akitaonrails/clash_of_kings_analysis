--pve怪头像
local PVEMonsterNode = class("PVEMonsterNode", cc.Node)
local PVEMonsterBlood = class("PVEMonsterBlood", cc.Node)
local PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")


 function PVEMonsterNode:create(monsterId,param)
    local node = PVEMonsterNode.new()
    if node:initNode(monsterId,param) then return node end
end

function PVEMonsterNode:initNode(monsterId,param)
    self.monsterId = monsterId
    registerNodeEventHandler(self)
    local config = PVEMapCtl:getPVEConfig():getMonsterConfig(monsterId)
    local baseMonsterIds= string.split(config.monster_team,";")
    local baseConfig = PVEMapCtl:getPVEConfig():getBaseMonsterConfig(baseMonsterIds[1])
    local monsterPic = config.icon and  config.icon or baseConfig.icon or ""
    local zoom = tonumber(config.zoom or baseConfig.zoom or 100)/100 *0.8
   --怪图标
    local pic = CCLoadSprite:createSprite(monsterPic.."_circle.png")
    --背景
    local bgPic = config.frame or baseConfig.frame or "PVE_guaiwu_bg_01"
    local bg =  CCLoadSprite:createSprite(bgPic..".png")
    bg:setAnchorPoint(0.5,0)
    self:addChild(bg)
    self:addChild(pic)
    bg:setPositionY(-bg:getContentSize().height*0.14)
    pic:setPositionY(bg:getContentSize().height/2 *0.9)
    local bgSize = bg:getContentSize()
    self.bgSize = bgSize
    self.index = param.index
    if config.restore_full_blood and config.restore_full_blood == "0" then
        self.index = param.index
        local maxHP = tonumber(config.soldier_number or baseConfig.soldier_number or 10000)
        local name = config.name or baseConfig.name
        local curHP = tonumber(param.curHp or maxHP) 
        local bloodNode = PVEMonsterBlood:create(curHP,maxHP,name)
        self:addChild(bloodNode)
        bloodNode:setPositionY(bgSize.height + 5 )
    else
        local lv = config.level_show or baseConfig.level_show or "0"
        self:addName(lv,bg:getPositionY())
    end
    self:setScale(zoom*(param.scale or 1))
    
    return true
end
function PVEMonsterNode:createClip(pic,r,pos)
    local stencilNode = cc.DrawNode:create()
    stencilNode:drawSolidCircle(pos,r,0,50,ccc3(255,255,255))
    local clip = ClipWithShapeNode:call("create")
    clip:call("setStencil", stencilNode)
    clip:addChild(pic)
    clip:call("setAlphaThreshold", 0.1)
    -- 有透明度的显示
    clip:call("setInverted", false)
    return clip
end
function PVEMonsterNode:addName(level,posY)
    local nameBg = CCLoadSprite:call("createSprite", "PVE_9_bg_03.png")
    nameBg:setScale(0.8,0.5)
    self:addChild(nameBg)
    nameBg:setPosition(ccp(0,posY))
    local lvSpr,width = self:getNumber(level,"lv","PVE_icon_")
    self:addChild(lvSpr)
    lvSpr:setPosition(ccp(0,posY))
    lvSpr:setScale(1.2)
end
function PVEMonsterNode:getNumber(num,specialStr,preStr)
    local node = cc.Node:create()
    num = tonumber(num)
    local numTbl = {}
    while num > 0 do
        local perNum = num % 10
        num = math.floor(num / 10)
        table.insert(numTbl, tostring(perNum))
    end
    table.insert(numTbl,specialStr or "lv")
    preStr = preStr or "PVE_icon_"
    for k=#numTbl, 1, -1 do
        local picName = string.format(preStr.."%s.png", numTbl[k])
        local spr = CCLoadSprite:call("createSprite", picName) 
        spr:setScale(0.5)
        spr:setPositionX(((#numTbl+1)/2-k)*20)
        node:addChild(spr)
    end
    return node,20 * #numTbl
end
function PVEMonsterNode:showBloodAni(num,pos,parent)
    local str = "-"..num
    local label ,width= self:getNumber(num,"minis","PVE_blood_")
    local hpSpr = CCLoadSprite:call("createSprite", "PVE_blood_HP.png") 
    label:addChild(hpSpr)
    hpSpr:setPositionX(-width/2-hpSpr:getContentSize().width/2)
    hpSpr:setScale(0.8)
    if parent then
        parent:addChild(label,1)
    else
        self:addChild(label)
    end
   
    label:setPosition(pos)
   
    --执行动作
    local time = 0.7
   -- local move = cc.MoveTo:create(time,ccp(pos.x,pos.y + 20))
    local scale = cc.ScaleTo:create(time,1.2)
    local callFunc = cc.CallFunc:create(function ()
         label:removeFromParent()
    end)
    --local spwan = cc.Spawn:create(move,scale)
    local seq = cc.Sequence:create(scale,callFunc)
    label:stopAllActions()
    label:runAction(seq)
end
function PVEMonsterNode:playBloodAni(tbl)
    if tbl.pointId and self.index ~=  tonumber(tbl.pointId) then
        return
    end
    if tbl.pve_special_effect_value then
        -- self:showBloodAni(tonumber(tbl.pve_special_effect_value),ccp(0,self.bgSize.height + 60))
    end
    if tbl.pt then
        --每一个回合掉血
        local instance =  PVEMapController:call("getInstance")
        local parent = instance:call("getMapAttackNode")
        local pos =  instance:call("getRangeViewPtByIndex", self.index)   
        self:showBloodAni(tonumber(tbl.pt),pos,parent)
    end
end
function PVEMonsterNode:onEnter()
    gNotifierCenter:listen("MSG_PVE_POINT_SPECIAL", self.playBloodAni, self)
   
end
function PVEMonsterNode:onExit()
    gNotifierCenter:ignore("MSG_PVE_POINT_SPECIAL", self.playBloodAni, self)
   
end
--血条node------------------------

function PVEMonsterBlood:create(curHp,maxHp,name)
    local node = PVEMonsterBlood.new()
    utils.getExtendClass( "Template_ui" ):create(node,"PVEMonsterBlood.ccbi",0,nil,true,{})
    if node:initNode(curHp,maxHp,name) then return node end
end
function PVEMonsterBlood:initNode(curHp,maxHp,name)
   self:setBloodBar(curHp,maxHp)
   self.ui.m_lbBlood:setString(curHp.."/"..maxHp)
   self.ui.m_lbName:setVisible(name~=nil)
   self.ui.m_lbName:setString(getLang(name))
   return true
end
--血条,固定分成10份
function PVEMonsterBlood:setBloodBar(curHp,maxHp)
    local MAX_NUM = 10
    local curExp = tonumber(curHp)
    local maxExp = tonumber(maxHp)
    local perExp = maxExp / MAX_NUM
    local curNum = math.ceil(curExp / perExp)
    if not self.sprExp then
        self.sprExp = {}
    end
    for i = 1, curNum do
        if not self.sprExp[i] then
            local sprExp = CCLoadSprite:createSprite("PVE-boss_xuetiao_bg03.png")
            sprExp:setSpriteWrapType(2)
            sprExp:setWrappingRect(cc.rect(0, 0, 14, 16))
            sprExp:setAnchorPoint(0, 0.5)
            self.ui.m_nodeBlood:addChild(sprExp)
            self.sprExp[i] = sprExp
            sprExp:setPositionX(16 * (i - 1))
        end
        self.sprExp[i]:setScaleX(1)
        self.sprExp[i]:setVisible(true)
    end
    local pro = curExp % perExp == 0 and 1 or (curExp % perExp) / perExp
    if self.sprExp[curNum] then
        self.sprExp[curNum]:setScaleX(pro)
    end
    if curNum >= MAX_NUM then
        return
    end
    for i = curNum + 1, MAX_NUM do
        if self.sprExp[i] then
            self.sprExp[i]:setVisible(false)
        end
    end
end
function PVEMonsterBlood:onEnter()
  
end
function PVEMonsterBlood:onExit()
   
end



return PVEMonsterNode
