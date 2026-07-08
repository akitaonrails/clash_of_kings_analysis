
local SBFCampSelectView = class("SBFCampSelectView", function ( )
    return PopupBaseView:create()
end)
local SBFCampCell = class("SBFCampCell", cc.TableViewCell)

local SBFCController = require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance()

function SBFCampCell:create(listNode)
    local cell = SBFCampCell.new(listNode)
    Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampCell_ui"):create(cell, 0)
    return cell
end

function SBFCampCell:ctor()
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then	
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
    self.m_campCtrl = SBFCampCtrl.getInstance()
end

function SBFCampCell:refreshCell(data,index,curCampId)
    self.idx = index
    self.m_data = data
    self.m_campId = data.campId
    self.m_campData = nil -- 自己报名的阵营
     
    self.m_maxUserNum = tonumber(self.m_campCtrl.m_maxUserNum)
    self.m_regNum = self.m_maxUserNum - (tonumber(data.regNum) or 0)
    self.m_full = self.m_regNum <= 0 and self.m_campCtrl.m_subFSM ~= SkyStageType.SKY_REGISTRATION
   
   
    self.m_sinInCamp = tonumber(data.campId) == self.m_campCtrl.m_cId and true or false -- false 是未报名
    self.ui.m_sinInLab:setVisible(false)
    --self.ui.m_sinInLab:setString(getLang("52661048"))
   
    if self.m_sinInCamp then
        self.ui.m_sinInLab:setVisible(true)
    end
    local color = cc.c3b(133, 75, 0)
    -- 名字（公示阶段显示报名数）
    local name = data.name == "" and  index or data.name -- getLang("52661130",data.campId)
    if self.m_campCtrl.m_subFSM ~= SkyStageType.SKY_REGISTRATION then
        local regNum =self.m_full and getLang("52661054") or self.m_regNum
        name = name.. "("..regNum..")"
        color = cc.c3b(220, 60, 65)
    end
    self.ui.m_nameLab:setString(getLang("52661034")..name)
    -- 已满显示红色
    if self.m_full then
        color = cc.c3b(220, 60, 65)
    end
    self.ui.m_nameLab:setColor(color)
    self:setSelect(curCampId)
  
    local angleData = self.m_campCtrl:getSkyAngleByType(tostring(tonumber(self.m_campCtrl.m_angleType)+1))
    if angleData == nil then
       return
    end
    self.ui.m_colorBg:setSpriteFrame((CCLoadSprite:call("loadResource", angleData.color_bg..".png")))
end

function SBFCampCell:onEnter()
    registerScriptObserver(self, self.refreshSelect, "GodGift.SelectDone")
end

function SBFCampCell:onExit()
    unregisterScriptObserver(self, "GodGift.SelectDone")
end

function SBFCampCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_cardSp, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    end
end


function SBFCampCell:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_cardSp, x, y) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) then
		if self.m_full and self.m_sinInCamp == false then
            if self.m_campCtrl.m_subFSM == SkyStageType.SKY_REGISTRATION then
                LuaController:flyHint("", "", getLang("52661055"))--该阵营已满，无法查看
                
            else
                if self.m_campCtrl.m_cId == - 2 then
                    LuaController:flyHint("", "", getLang("52661055"))--该阵营已满，无法查看
                else
                    LuaController:flyHint("", "", getLang("52661045"))--您只能查看自己的阵营
                end
            end
            return
        end
        CCSafeNotificationCenter:postNotification("SELECT_CAMP",CCInteger:create(atoi(self.m_campId)))
    end
end

-- 设置选中状态
function SBFCampCell:setSelect(id)
    local bg = "tiankongzhanchang21.png"
    local y = self:getContentSize().height/2 + 3 -- 不居中 加一个偏移
    local color = cc.c3b(133, 75, 0)
    -- 选中
    if id == tonumber(self.m_campId) then
        color = cc.c3b(139, 99, 47)
        bg = "tiankongzhanchang19.png"
        --y = self:getContentSize().height - 15
    end
    local sinInDes = ""
    -- 已满
    if self.m_full then
        bg = "tiankongzhanchang20.png"
        color = cc.c3b(71, 85, 54)
        --y = self:getContentSize().height - 15
        --sinInDes = getLang("52661054")
    end
    -- 已报名
    if self.m_sinInCamp then
        --bg = "tiankongzhanchang20.png"
        color = cc.c3b(29, 117, 43)
        y = self:getContentSize().height - 15
        sinInDes = getLang("52661043")
    end
    -- 已满 且是 当前报名阵营
    if self.m_full and self.m_sinInCamp and id == tonumber(self.m_campId) then
        bg = "tiankongzhanchang32.png"
        sinInDes = getLang("52661043")
    end
    self.ui.m_sinInLab:setString(sinInDes)
    self.ui.m_nameLab:setPositionY(y)
    self.ui.m_nameLab:setColor(color)
    self.ui.m_sinInLab:setColor(color)
    self.ui.m_cardSp:setSpriteFrame(CCLoadSprite:call("loadResource", bg))
    if self.m_campCtrl.m_subFSM ~= SkyStageType.SKY_REGISTRATION then
        self.ui.m_sinInLab:setString(getLang("52661046"))
    end
end

function SBFCampSelectView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face")
	local view = SBFCampSelectView.new()
    Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampSelectView_ui"):create(view, 0)
    if view:initView() then
       return view
    end
end
-- initView -- 初始化视图
function SBFCampSelectView:initView()
	self.m_campCtrl = SBFCampCtrl.getInstance()
    self.m_curCampId = 0
    self.m_isFirst = false
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
    local function touchHandle (eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

    self:initTableView()
    self:showView()
    return true
end

function SBFCampSelectView:onEnter()
    self.ui.m_titleTxt:setString(getLang("52661042"))
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.onSelectCamp, "SELECT_CAMP") 
    registerScriptObserver(self, self.refreshAngle, "REFRESH_CAMP") 
	registerScriptObserver(self, self.onSignUpSuccess, "skyGameHandler.signUp")
end

function SBFCampSelectView:onExit()
	unregisterScriptObserver(self, "skyGameHandler.signUp")
    unregisterScriptObserver(self, "REFRESH_CAMP")
    unregisterScriptObserver(self, "SELECT_CAMP")
    --gNotifierCenter:ignoreScope(self)
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
    
end
-- 选择阵营回调
function SBFCampSelectView:onSelectCamp(pObj)
    if pObj then
        local cInt = tolua.cast(pObj, "CCInteger")
        if cInt then
            if self.m_campCtrl.m_subFSM ~= SkyStageType.SKY_REGISTRATION and self.m_campCtrl.m_cId > -1 and self.m_campCtrl.m_cId ~= cInt:getValue() then
                LuaController:flyHint("", "", getLang("52661045"))
                return
            end
            self.m_curCampId = cInt:getValue()
            for i,v in pairs(self.m_cellTbl) do
                v:setSelect(self.m_curCampId)
            end
            self:showBottomBtn()
        end
    end
end

function SBFCampSelectView:showView()
    self:initCurCampId()
    local curStage = self.m_campCtrl:getDetailById(self.m_campCtrl.m_subFSM)
    if curStage == nil then
        return
    end

    self.m_curStage = curStage
    self.ui.m_stageName:setString(getLang(curStage.name))
    self.m_tableView:reloadData()
    self.m_angle = {}
    self.m_clipNode = {}
    self.m_selectIdx = tonumber(self.m_campCtrl.m_angleType) + 1
    for i = 1, 4, 1 do
        self:initAngle(i)
    end
    self:showBottomBtn()
    if self.m_campCtrl.m_curMainFSM == SkyMainStageType.SKY_MATCH then
        self.m_time =  self.m_campCtrl:getStageEndTime(self.m_campCtrl.m_subFSM)
        self.hasInit = true
        self:update()
        self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
   end
end
-- 倒计时
function SBFCampSelectView:update()
    if not self.hasInit then
        return
    end
    local curTime = getTimeStamp()    
    if curTime > self.m_time then
        -- 本轮结束
        self.hasInit = false
        --self.m_campCtrl:reqAngelCamp("")
        self:closeSelf()
        return
    elseif curTime <= self.m_time then
        -- 剩余时间
        self.ui.m_stageName:setString(getLang(self.m_curStage.name).."："..format_time(self.m_time - curTime))
    end
end

function SBFCampSelectView:refreshAngle()
    self:angleAction(self.m_showIdx)
    self:initCurCampId()
    self:refreshView()
end

function SBFCampSelectView:onSignUpSuccess(ref)
    if ref then        
        local cId = ref:getCString()
        for i = 1, #self.m_campCtrl.m_angelArray, 1 do
            if cId == self.m_campCtrl.m_angelArray[i].campId then
                self.m_campCtrl.m_angelArray[i].regNum = tostring(tonumber(self.m_campCtrl.m_angelArray[i].regNum) + 1)
                break
            end
        end
    end
    self:refreshView()
end

function SBFCampSelectView:refreshView()
    self.m_tableView:reloadData()
    self:showBottomBtn()
    runTimeDelayFunc(self, function ()
        self.m_canSelect = true
    end, 0.5)
end

function SBFCampSelectView:initCurCampId()
    self.m_curCampId = -2
    -- 已经报名的 优先展示自己的阵营
    for key, v in pairs(self.m_campCtrl.m_angelArray) do
        if tonumber(v.campId) == tonumber(self.m_campCtrl.m_cId) then
            self.m_curCampId = tonumber(v.campId)
            break
        end
    end
    if self.m_campCtrl.m_subFSM ~= SkyStageType.SKY_REGISTRATION then
        if self.m_campCtrl.m_cId < -1 then
        -- 未报名的 找没有满的阵营
            -- for key, v in pairs(self.m_campCtrl.m_angelArray) do
            --     if tonumber(v.regNum) ~= tonumber(self.m_campCtrl.m_maxUserNum) then
            --         self.m_curCampId = tonumber(v.campId)
            --         break
            --     end
            -- end
        else
            -- 公式、补偿阶段 已经报名的 默认显示自己阵营的数据
            self.m_curCampId = tonumber(self.m_campCtrl.m_cId)
        end
    else
        if self.m_campCtrl.m_cId < -1 then
            self.m_curCampId = self.m_campCtrl.m_angelArray[1].campId
        end
    end
   
end
-- 初始化天使
function SBFCampSelectView:initAngle(idx)
    local spineName = {"angleHelpSpine","angleNewSpine","angleLibraSpine","angleWarSpine"}
    local angleData = self.m_campCtrl:getSkyAngleByType(tostring(idx))
    if angleData == nil then
        return
    end
    local spr = CCLoadSprite:call("createSprite", angleData.pic..".png")
    local angle = CCLoadSprite:call("createSprite", "angle_"..idx..".png")
    angle:setPosition(cc.p(spr:getContentSize().width/2,spr:getContentSize().height/2))
    angle:setTag(111)
    angle:setScale(idx == self.m_selectIdx and 1 or 0.8)
    
    -- local angle =  utils.createSpineAnimation("sk_"..spineName[idx]..".atlas",spineName[idx]..".json")
    -- --m_pNodeEffect
    -- if angle then 
    --     angle:setPosition(cc.p(spr:getContentSize().width/2,0))
	--     angle:setAnimation(0, "animation", true)
    --     angle:setTag(111)
    --     angle:setScale(idx == self.m_selectIdx and 1 or 0.8)
    --    -- self.ui.m_pNodeBottom:addChild(angle)
    -- end 
    spr:addChild(angle)
 
    local size = self.ui["m_angleNode"..idx]:getContentSize()
    local width = self.m_selectIdx == idx and size.width or size.width /2 
    local clipNode = CCClipNode:call("create", size.width, size.height)
    clipNode = tolua.cast(clipNode, "cc.Node")
    self.ui["m_angleNode"..idx]:addChild(clipNode)
    clipNode:addChild(spr)
    table.insert(self.m_clipNode,clipNode)

    clipNode:setContentSize(cc.size(width, size.height))
    spr:setPosition(cc.p(width * 0.5, size.height * 0.5))
    table.insert(self.m_angle,spr)
    if  self.m_selectIdx == 3 or self.m_selectIdx == 4 then
        self.ui["m_angleNode2"]:setPositionX(self.ui["m_angleNode2"]:getPositionX() - width/5)
    end
    if self.m_selectIdx == 4 then
        self.ui["m_angleNode3"]:setPositionX(self.ui["m_angleNode3"]:getPositionX() - width/5)
    end

    local nameNode = cc.Node:create()
    nameNode:setContentSize(cc.size(width, size.height))
    nameNode:setTag(333)
    nameNode:setScale(idx == self.m_selectIdx and 1 or 0.8)
	spr:addChild(nameNode)
	nameNode:setPosition(cc.p(idx == self.m_selectIdx and 0 or 30 , 0))

    local mask = cc.LayerColor:create(cc.c4b(0, 0, 0, 150),256,474)
    mask:setAnchorPoint(cc.p(0, 0))
    mask:setPosition(cc.p(0,0))
    mask:setTag(222)
    spr:addChild(mask)
    if idx == self.m_selectIdx then
        mask:setVisible(false)
    else
        mask:setVisible(true)
    end
 
    local label0 = CCLabelIF:call("create1",getLang(angleData.title))
    label0:call("setFontSize", 20)
    label0:call("setColor",cc.c3b(255,255,255))
    label0:setPositionY(80)
    label0:setPositionX(spr:getContentSize().width/2)
    label0:setScaleX(idx > 1 and -1 or 1)
    nameNode:addChild(label0)
    local label1 = CCLabelIF:call("create1",getLang(angleData.name))
    label1:call("setFontSize", 20)
    label1:call("setColor",cc.c3b(255,255,255))
    label1:setPositionY(-30)
    label1:setPositionX(0)
    label1:setScaleX(idx > 1 and -1 or 1)
    label0:addChild(label1)

    local label2 = CCLabelIF:call("create1",getLang("52661118"))
    label2:setTag(444)
    label2:call("setFontSize", 20)
    label2:call("setColor",cc.c3b(132,233,170))
    label2:setPositionY(110)
    label2:setPositionX(spr:getContentSize().width/2)
    label2:setScaleX(idx > 1 and -1 or 1)
    label2:setVisible(false)
    nameNode:addChild(label2)
end
-- 天使动画
function SBFCampSelectView:angleAction(idx)
    -- if idx == self.m_selectIdx then
    --     return
    -- end
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    local width = {}
    local curX = {}
    for i = 1, 4, 1 do
        local size = self.ui["m_angleNode"..i]:getContentSize()
        width[i] = idx == i and size.width/2 or size.width
        curX[i] = self.ui["m_angleNode"..i]:getPositionX()
        local angle = self.m_angle[i]:getChildByTag(111)
        if angle then
            angle:setScale(idx == i and 1 or 0.8)
        end
        local nameNode = self.m_angle[i]:getChildByTag(333)
        if nameNode then
            nameNode:setPosition(cc.p(idx == i and 0 or 30 , 0))
            nameNode:setScale(idx == i and 1 or 0.8)
        end
        local mask = self.m_angle[i]:getChildByTag(222)
        if idx == i then
            mask:setVisible(false)
        else
            mask:setVisible(true)
        end
        if i > idx then
           -- self.ui["m_angleNode"..i]:setPositionX(self.ui["m_angleNode"..i]:getPositionX()+size.width /2)
        end
    end
    local selectIndex = self.m_selectIdx
    self.m_selectIdx = idx
    
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
        --print("angleAction1111".."====")
        for i = 1, #self.m_angle, 1 do
            if i == idx or i == selectIndex then
                local size = self.ui["m_angleNode"..i]:getContentSize()
                if idx == i then
                    if width[i] < size.width then
                        width[i] = width[i] + 25
                    end    
                    if width[i] > size.width then
                        width[i] = size.width
                    end          
                else
                    if width[i] > size.width/2 then
                        width[i] = width[i] - 25
                    end
                    if width[i] < size.width/2 then
                        width[i] = size.width/2
                    end  
                end
                self.m_clipNode[i]:setContentSize(cc.size(width[i], size.height))
                self.m_angle[i]:setPosition(cc.p(width[i] * 0.5, size.height * 0.5))
            end
            self:upDataPos(idx,curX,i,selectIndex)
        end
    end, 0.1, false))
    

end
-- 更新位置
function SBFCampSelectView:upDataPos(idx,curX,i,selectIndex)
   -- print("angleAction22222".."====")
    if idx > selectIndex then
        if idx == 3 and i == 2 then
            curX[i] = curX[i] - 25
            if curX[i] < (i - 1) * 128 then
                curX[i] = (i - 1) * 128
            end
            self.ui["m_angleNode"..i]:setPositionX(curX[i])
            --print("m_angleNode"..i.."====", curX[i])
        elseif idx == 4 and (i == 2 or i == 3 ) then
            curX[i] = curX[i] - 25
            if curX[i] <  (i - 1) * 128 then
                curX[i] =  (i - 1) * 128
            end
            self.ui["m_angleNode"..i]:setPositionX(curX[i])
            --print("m_angleNode"..i.."====", curX[i])
        end
    elseif selectIndex - idx > 1 then
        if i < selectIndex then
            curX[i] = curX[i] + 25
            if curX[i] > i * 128 then
                curX[i] = i * 128
            end
            self.ui["m_angleNode"..i]:setPositionX(curX[i])
            --print("m_angleNode"..i.."====", curX[i])
        end
    else
        if (idx == 3 and i == 3) or (idx == 2 and i == 2 ) then
            curX[i] = curX[i] + 25
            if curX[i] > i * 128 then
                curX[i] = i * 128
            end
            self.ui["m_angleNode"..i]:setPositionX(curX[i])
            --print("m_angleNode"..i.."====", curX[i])
        end
    end
end
-- 显示底部按钮
function SBFCampSelectView:showBottomBtn()
    local state_des = ""
    self.ui.m_signIn:setVisible(true)
    self.ui.m_check:setPositionX(136)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_check, getLang("52661047"))
    local singIn_bg = self.m_campCtrl.m_cId > -1 and "Common666_butten_hong_da" or "Common666_butten_lv_zhong"
    self.ui.m_signIn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite",singIn_bg..".png"), CCControlStateNormal)
    self.ui.m_signIn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite",singIn_bg..".png"), CCControlStateHighlighted)
    local angleData = self.m_campCtrl:getSkyAngleByType(tostring(tonumber(self.m_campCtrl.m_angleType)+1))
    if angleData == nil then
        return
    end
   
    -- 报名阶段
    if self.m_campCtrl.m_subFSM == SkyStageType.SKY_REGISTRATION then
        -- 已经报名
        if self.m_campCtrl.m_cId > -1 then
            state_des = getLang("52661051")
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_signIn, getLang("52661049"))
        else
            -- 未报名
            state_des = getLang("52661050")
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_signIn, getLang("52661048"))
        end
    -- 公示阶段
    elseif  SBFCController:isRRPeriod_SingUp() then
          if self.m_campCtrl.m_cId > -1 then
            state_des = getLang("52661051")
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_signIn, getLang("52661049"))
        else
            -- 未报名
            state_des = getLang("52661050")
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_signIn, getLang("52661048"))
        end
    elseif self.m_campCtrl.m_subFSM == SkyStageType.SKY_PUBLICITY then
        -- 报名未成功
        if self.m_campCtrl.m_cId == -2 then
            state_des = getLang("52661053")
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_check, getLang("52661047")) 
        -- 报名成功
        elseif self.m_campCtrl.m_cId > -1 then
            --local campData = self.m_campCtrl:getCampDataById(self.m_campCtrl.m_cId)
            --if campData  then
                local angle = self.m_campCtrl:getSkyAngleByType(tostring(tonumber(self.m_campCtrl.m_signAngleType)+1))
                local name = getLang(angle.name).."-"..self.m_campCtrl.m_campCoding
                state_des = getLang("52661052",name)
            --end
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_check, getLang("52661046"))
           -- self.ui.m_check:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Common666_butten_lv_zhong.png"), CCControlStateNormal)
           -- self.ui.m_check:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Common666_butten_lv_zhong.png"), CCControlStateHighlighted)
        end
        -- if self.m_curCampId == self.m_campCtrl.m_cId then
           
        -- else
            
        -- end
        self.ui.m_signIn:setVisible(false)   
        self.ui.m_check:setPositionX(self:getContentSize().width/2)
    -- 补偿阶段
    elseif self.m_campCtrl.m_subFSM == SkyStageType.SKY_COMPENSATE then
        if  self.m_campCtrl.m_cId > -1 then
            self.ui.m_signIn:setVisible(false)
            self.ui.m_check:setPositionX(self:getContentSize().width/2)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_check, getLang("52661046"))
            self.ui.m_check:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Common666_butten_lv_zhong.png"), CCControlStateNormal)
            self.ui.m_check:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Common666_butten_lv_zhong.png"), CCControlStateHighlighted)
            state_des = self:getStateDes()
        else
            state_des = getLang("52661050")
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_signIn, getLang("115020"))
            --self.ui.m_signIn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Common666_butten_hong_da.png"), CCControlStateNormal)
            --self.ui.m_signIn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Common666_butten_hong_da.png"), CCControlStateHighlighted)
        end
    end
    self.ui.m_selectDes:setString(state_des)
    
    -- 根据天使类型切换背景
    --local skin = {"tiankongzhanchang181.png","tiankongzhanchang182.png","tiankongzhanchang183.png","tiankongzhanchang184.png"}
    if angleData.angle_bg then
        self.ui.m_listBg:setSpriteFrame(CCLoadSprite:call("loadResource", angleData.angle_bg..".png"))
    end
   
    for i = 1, 4, 1 do
        local nameNode = self.m_angle[i]:getChildByTag(333)
        if nameNode then
            local visible = tonumber(self.m_campCtrl.m_signAngleType)+1 == i and true or false
            nameNode:getChildByTag(444):setVisible(visible)
        end
    end
end

-- 初始化tableVIew
function SBFCampSelectView:initTableView()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end
    --self.ui.m_listNode:setPositionY(self.ui.m_topNode:getPositionY() - self.ui.m_topNode:getContentSize().height - 70)
    local height = self.ui.m_listNode:getPositionY() - 170
    self.ui.m_listNode:setContentSize(cc.size(600,height))
    local size =self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.m_cellTbl = {}
end

function SBFCampSelectView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.m_campCtrl.m_angelArray then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = SBFCampCell:create(self.ui.m_listNode) 
    end

    cell:refreshCell(self.m_campCtrl.m_angelArray[luaIdx],luaIdx,self.m_curCampId)
    self.m_cellTbl[idx] = cell
	return cell
end

function SBFCampSelectView:numberOfCellsInTableView()
    return math.ceil(#self.m_campCtrl.m_angelArray / 4)
end

function SBFCampSelectView:numberOfGridsInCell()
    return 4
end

function SBFCampSelectView:gridSizeForTable()
    return 150, 80
end

function SBFCampSelectView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function SBFCampSelectView:onTouchEnded(x, y)
    if tonumber(x) == nil then 
        return 
    end
	if (self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
        if isTouchInside(self.ui.m_topNode,x,y) then
            local index = math.ceil(x / 128)
            if self.m_canSelect == false then
                return
            end
            
            if x < (self.m_selectIdx -1 ) * 128 then
                self.m_showIdx = index
                --self:angleAction(index)
            elseif  x > 256 + (self.m_selectIdx -1 ) * 128 then
                --self:angleAction(index - 1)
                self.m_showIdx = index - 1
            else
               -- self:angleAction(self.m_selectIdx)
               return
            end
            if self.m_showIdx == self.m_selectIdx then
                return
            end
            --runTimeDelayFunc(self, function ()
                self.m_campCtrl:reqAngelCamp(tostring(self.m_showIdx)-1)
            --end, 0.7)
            self.m_canSelect = false
        end
	end
end
-- 查看
function SBFCampSelectView:onCheckClick()
    local campId = self.m_curCampId
    if campId == -2  then
        LuaController:flyHint("", "", getLang("52661050"))
        return
    end
    if self.m_campCtrl.m_subFSM == SkyStageType.SKY_PUBLICITY and self.m_campCtrl.m_cId > -1 then
        campId = self.m_campCtrl.m_cId
    end
    SBFCampCtrl.getInstance():reqAngelCampSigUpRank(campId)
   
end
-- 报名
function SBFCampSelectView:onSignInClick()
    local YesNoDialog3 = Drequire('game.CommonPopup.YesNoDialog3')
    if self.m_campCtrl.m_cId > -1 then
        -- 取消报名
        local function callfunc()
            SBFCampCtrl.getInstance():reqCancelSignIn(self.m_campCtrl.m_cId)
        end  
        local view = YesNoDialog3.create("", getLang("52661141"), callfunc, {oneBtnOK = false})      	
        PopupViewController:addPopupView(view)
    else
        if self.m_curCampId == -2 then
            LuaController:flyHint("", "", getLang("52661050")) 
            return 
        end
        local function callfunc()
            if self.m_curCampId then
                SBFCampCtrl.getInstance():reqSignIn(self.m_curCampId)
            end
        end  
        local des = getLang("52661140")
        if self.m_campCtrl.m_subFSM == SkyStageType.SKY_COMPENSATE then
            des = getLang("52661261")
        end
        local view = YesNoDialog3.create("",des , callfunc, {oneBtnOK = false})      	
        PopupViewController:addPopupView(view)
    end
end

function SBFCampSelectView:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end

function SBFCampSelectView:onHelpClick(pSender, event)
	--FaqHelper:call("showSingleFAQ", "45337")
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang("52661403"),{textColor=cc.c3b(184,172,132),ccb="SBFSkyBattleStageIllustrateNew.ccb"})
    PopupViewController:addPopupView(view)
end

function SBFCampSelectView:getStateDes()
    if self.m_campData == nil then
        for key, v in pairs(self.m_campCtrl.m_angelArray) do
            if tonumber(v.campId) == self.m_campCtrl.m_cId then
                self.m_campData = v
                break;
            end
        end
    end
    
    local angleInfo = SBFCampCtrl.getInstance():getSkyAngleByType(tostring(tonumber(self.m_campData.angelType)+1))
    if self.m_campData == nil or angleInfo == nil then
        return
    end
    local name = getLang(angleInfo.name).."-"..self.m_campCtrl.m_campCoding            
    local des = getLang("52661052",name)
    return des 
end
return SBFCampSelectView
