--阵法8个科技球界面

local TacticalDepUnLockView = class("TacticalDepUnLockView",function ()
    return PopupBaseView:create()
end)
TacticalDepUnLockView.__index = TacticalDepUnLockView

local NodePosTbl={
    [1]={p_start= ccp(0,300), p_end = ccp(0,220)},
    [2]={p_start= ccp(80.5,80.5), p_end = ccp(155.5,155.5)},
    [3]={p_start = ccp(80.5,0), p_end = ccp(220,0)},
    [4]={p_start = ccp(80.5,-80.5), p_end = ccp(155.5,-155.5)},
    [5]={p_start = ccp(0,-120), p_end = ccp(0,-220)},
    [6]={p_start = ccp(-80.5,-80.5), p_end = ccp(-155.5,-155.5)},
    [7]={p_start = ccp(-120,0), p_end = ccp(-220,0)},
    [8]={p_start = ccp(-80.5,80.5), p_end = ccp(-155.5,155.5)},
}

local pageSprTbl = {
    [1]={left="Tactical_left1.png",right="Tactical_right1.png"},
    [2]={left="Tactical_left2.png",right="Tactical_right2.png"},
}

function TacticalDepUnLockView:create(aormationId)
    local view = TacticalDepUnLockView.new()
    Drequire("game.TacticalDeploy.TacticalDepUnLockView_ui"):create(view,1)
    if view:initView(aormationId) then
        return view
    end
end

function TacticalDepUnLockView:initView( aormationId )
    CCLoadSprite:call("doResourceByCommonIndex", 5, true)
    self.m_aormationId = aormationId
    self.ctl = TacticalDepController.getInstance()    
    self:setPropInfo()   
    self.ui.m_propTitle:setString(getLang("5600027"))
    self.ui.m_titleTxt:setString(getLang("9700201"))
    -- self:refreshView()
    self:showItemAct(1)
    -- self:addParticle()
    self:addAormationSpr()
    self.m_openNum = 0
    self.upgradeArmyType = 0    
    return true
end

function TacticalDepUnLockView:onEnter( )
    self:checkNeedRefresh()
    self:call("setTitleName", getLang("9700201"))
    registerScriptObserver(self,self.refreshView,"TacticalDepUnLockView.refreshView")
    registerScriptObserver(self,self.addLvUpParticle,"TacticalDepUnLockView.learnAormation")    

    local fade_in = cc.FadeIn:create(1.2)
    local fade_out = cc.FadeOut:create(1.2)
    local sequence = cc.Sequence:create(fade_in,fade_out)
    local action   = cc.RepeatForever:create(sequence)
    self.ui.m_pic_light:runAction(action)

    local delay = cc.DelayTime:create(1.0)
    local func = cc.CallFunc:create(
        function ()
            self:addParticle()
        end
    )
    self.ui.m_nodeBgPar1:runAction(cc.Sequence:create(delay,func))

    if self.m_openNum > 0 then
        local key = self:getUpgradingAorKey()
        if key ~= "" then
            local view = Drequire("game.TacticalDeploy.TacticalDepLvUpView"):create(key,1)
            PopupViewController:addPopupView(view)
        end
    else
        self.m_openNum = self.m_openNum + 1
    end
    
end

function TacticalDepUnLockView:onExit( )
    unregisterScriptObserver(self,"TacticalDepUnLockView.refreshView")
    unregisterScriptObserver(self,"TacticalDepUnLockView.learnAormation") 
end

function TacticalDepUnLockView:refreshView()
    self.LvUpTpye = nil  
    self:showItemAct(0)
    self:setPropInfo()
end

--播放聚焦动画
function TacticalDepUnLockView:showItemAct(type)
    local viewSize = self:getContentSize()
    local info = self.ctl.TacticalActData[self.m_aormationId].propInfo
    local sNode = self.ui.m_sNode
    for k,v in pairs(info or {}) do
        local level = v.level
        local finishTime = v.finishTime
        local tempNode = sNode:getChildByTag(k)
        tempNode:removeAllChildren()
        local tbl = {id = self.m_aormationId,armyType = k,level = level,parent=self,finishTime=finishTime,}
        local node = Drequire("game.TacticalDeploy.TacticalDepUnLockItem"):create(tbl,viewSize)
        tempNode:addChild(node)
        local func1 = cc.CallFunc:create(
            function()
                local spr = node.ui.m_light_bg
                local fadein = cc.FadeIn:create(0.3)
                local fadeout = cc.FadeOut:create(0.35)         
                local sequence = cc.Sequence:create(fadein,fadeout,fadein,cc.CallFunc:create(
                    function()
                        node:setBGLight()
                    end))
                spr:runAction(sequence)
            end
        )
        if type == 1 then
            tempNode:setScale(0.01)            
            local start_pos = NodePosTbl[k].p_start
            tempNode:setPosition(start_pos)
            local end_pos = NodePosTbl[k].p_end--ccp(NodePosTbl[k].x*0.6,NodePosTbl[k].y*0.6)            
            -- tempNode:setScale(2.5)
            tempNode:setScale(0)
            local scale_to = cc.ScaleTo:create(0.3,1)
            local move_to = cc.MoveTo:create(0.2,end_pos)            
            local spwan = cc.Spawn:create(scale_to,move_to)
            local delay = cc.DelayTime:create(0.05*k)
            local scale_to2 = cc.ScaleTo:create(0.05,1.3)
            local scale_back = cc.ScaleTo:create(0.01,1)
            local seq = cc.Sequence:create(delay,spwan,scale_to2,scale_back, func1)
            tempNode:runAction(seq)
        else    
            local delay = cc.DelayTime:create(0.05*k)
            local seq = cc.Sequence:create(delay,func1)
            tempNode:runAction(seq)
        end
    end
end

--属性信息
function TacticalDepUnLockView:setPropInfo()    
    local info = self.ctl.TacticalActData[self.m_aormationId].propInfo
    self.DataTbl = {}
    for k,v in pairs(info or {}) do
        local level = v.level
        if level > 0 then      
            local key = self.m_aormationId.."_"..tostring(k).."_"..tostring(level)
            local prop_data = self.ctl.TacticalPropInfo[key]
            local eff_names =  string.split(prop_data.effect_name,"|")
            local eff_values = string.split(prop_data.effect_value,"|")
            local descTbl = string.split(prop_data.description,"|")
            local subProps = {}
            --验证一下
            if #eff_names == #eff_values then
                for i=1,#eff_names do
                    self.DataTbl[#self.DataTbl+1] = {data=prop_data,desc = descTbl[i],effect_name = eff_names[i],effect_value = eff_values[i],type=1}
                end
            else
                dump("error!! TacticalDepUnLockView:setPropInfo,CHECK XML TABLE")
            end
        end     
    end
    self.ui:setTableViewDataSource("m_propTbl",self.DataTbl)
    if #self.DataTbl == 0 then
        self.ui.m_tipslabel:setVisible(true)
        self.ui.m_tipslabel:setString(getLang("9700267"))
    else
        self.ui.m_tipslabel:setVisible(false)
    end
end

function TacticalDepUnLockView:cellSizeForTable()
    return 640,33
end

--阵法书籍背景图
function TacticalDepUnLockView:addAormationSpr()
    --m_bookSprNode
    self.ui.m_bookSprNode:removeAllChildren()
    local index = tonumber(self.ctl.TacticalActData[self.m_aormationId].index) or 1
    local spr_right = pageSprTbl[index].right
    local spr_left = pageSprTbl[index].left
    local spr1 = CCLoadSprite:createSprite(spr_right)
    spr1:setFlipX(true)
    spr1:setAnchorPoint(ccp(0,0.5))
    spr1:setOpacity(255)
    spr1:setPositionY(11)
    self.ui.m_bookSprNode:addChild(spr1)

    local spr2 = CCLoadSprite:createSprite(spr_left)
    spr2:setFlipX(true)
    spr2:setAnchorPoint(ccp(1,0.5))
    spr2:setOpacity(255)
    spr2:setPositionY(11)
    self.ui.m_bookSprNode:addChild(spr2)
end

--添加粒子特效
function TacticalDepUnLockView:addParticle()
    local tblParticle = {
            {"m_nodeBgPar1","shenqi_3",0,0},
            {"m_nodeBgPar1","shenqi_5",0,0}
        }
    self.ui["m_nodeBgPar1"]:removeAllChildren()
    
    for _,parInfo in pairs(tblParticle) do 
        local particle = ParticleController:call("createParticle", parInfo[2])
        if particle then
            self.ui[parInfo[1]]:addChild(particle)
            particle:setContentSize(99999,99999)
            particle:setPosition(parInfo[3],parInfo[4])
        end
    end
end

--研习阵法球后特效
function TacticalDepUnLockView:addLvUpParticle(Ref)
    local armyType = Ref:getValue() or -1
    if armyType == -1 then
        return
    end
    self.LvUpTpye = armyType
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"

    local particle = ParticleController:call("createParticleForLua", plistPath..'fangzhen__expF_3')   
    if nil ~= particle then
        particle:setStartColor(cc.c4f(1.0, 0.9, 0, 1.0))
        particle:setEndColor(cc.c4f(0, 0, 0, 0))
        particle:setPositionType(1)
        particle:setAutoRemoveOnFinish(true)
        self.ui.m_nodeBgPar2:addChild(particle)
        local move1 = cc.MoveTo:create(0.85, NodePosTbl[armyType].p_end)
        local ease1 = cc.EaseExponentialOut:create(move1)
        local rmv = cc.RemoveSelf:create()
        local function callback() 
            for i = 1, 8 do
                local particle2 = ParticleController:call("createParticleForLua", plistPath..'fangzhen_'..i)  
                if particle2 then
                    local node = self.ui.m_sNode:getChildByTag(armyType)
                    node:addChild(particle2)
                end
            end
        end
        local call = cc.CallFunc:create(callback)
        particle:runAction(cc.Sequence:create(ease1, call, rmv))
    end
end

--检查当前界面是否需要刷新
function TacticalDepUnLockView:checkNeedRefresh()
    -- dump("hxq TacticalDepUnLockView:checkNeedRefresh() ")
    if self.LvUpTpye then
        -- dump(self.LvUpTpye,"hxq self.LvUpTpye is ")
        self:refreshView()
    end
end

--获取当前阵法正在升级的科技球key
function TacticalDepUnLockView:getUpgradingAorKey()
    local key = ""
    local propInfo = self.ctl.TacticalActData[self.m_aormationId].propInfo or {}
    for index = 1, #propInfo do
        if propInfo[index].finishTime > 0 then
            key = self.m_aormationId.."_"..index.."_"..propInfo[index].level
            break
        end
    end
    return key
end

function TacticalDepUnLockView:onClickFAQ()
    FaqHelper:call("showSingleFAQ", "45301")
end
return TacticalDepUnLockView
