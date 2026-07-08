-- 【英雄抽卡奖池单元格：视图类】
-- 【Awen 2018-1-19】

local HeroManager = require("game.hero.HeroManager")

local HeroLuckdrawRewardPoolCell = class("HeroLuckdrawRewardPoolCell", function()
    return cc.Layer:create()
end)

HeroLuckdrawRewardPoolCell.__index = HeroLuckdrawRewardPoolCell

function HeroLuckdrawRewardPoolCell.create(  )
    local view = HeroLuckdrawRewardPoolCell.new()
    Drequire("game.hero.LuckDraw.HeroLuckdrawRewardPoolCell_ui"):create(view, 0)
    if view:initView(  ) == false then
        return nil
    end
    return view
end

function HeroLuckdrawRewardPoolCell:initView(  )
	Dprint('HeroLuckdrawRewardPoolCell:initView')
    self.m_nodeCell = {self.ui.m_nodeCell_1, self.ui.m_nodeCell_2, self.ui.m_nodeCell_3}
    self.m_bg = {self.ui.m_bg_1, self.ui.m_bg_2, self.ui.m_bg_3}
    self.m_iconNode = {self.ui.m_iconNode_1, self.ui.m_iconNode_2, self.ui.m_iconNode_3}
    self.m_name = {self.ui.m_name_1, self.ui.m_name_2, self.ui.m_name_3}
    self._nodeAct = {self.ui.m_labelNode1, self.ui.m_labelNode2, self.ui.m_labelNode3}
    self._labelAct = {self.ui.m_Label1, self.ui.m_Label2, self.ui.m_Label3}
    return true
end

function HeroLuckdrawRewardPoolCell:refreshCell(info , idx)
	Dprint('HeroLuckdrawRewardPoolCell:refreshCell')
	self.info = info
    self.updateTimeList = {}
    if info.type == 0 then  --数据单元格
    	self.ui.m_cellLine:setVisible(true)
        self.ui.m_splitLine:setVisible(false)

        for i=1,3 do
        	if i <= #info.data then
                local data = info.data[i]
        		self.m_nodeCell[i]:setVisible(true)
        		self.m_iconNode[i]:removeAllChildren()
        		if info.changecolor then
        			self.m_name[i]:setColor(cc.c3b(255,255,255))
        		end
        		local heroInfo = HeroManager.getHeroInfoById(data.id)
        		if heroInfo then	-- 英雄
        			local frame = CCLoadSprite:call('getSF', string.format('hero_luckdraw_bg%d.png', tonumber(heroInfo.type or 0)))
		            if frame then
		                self.m_bg[i]:setScale(1.5)
		                self.m_bg[i]:setSpriteFrame(frame)
		            end
		            
		            local head = HeroManager.createHeroHead(data.id)
		            if head then
		                head:setScale(0.7)
		                head:setAnchorPoint(cc.p(0.5, 0.5))
		                head:setTag(1)
		                self.m_iconNode[i]:addChild(head)
		            end
		            self.m_name[i]:setString(getLang(heroInfo.name))
        		else	-- 道具
        			local itemColor = CCCommonUtilsForLua:getPropById(tostring(data.id), "color")
				    local color = math.min(math.max((tonumber(itemColor)) , 0) , 5)
				    -- 因为英雄的背景道具背景规则不一致，需要重新匹配，背景以英雄为准
				    -- 英雄：012345，白橙绿蓝紫金
				    -- 道具：012345，白绿蓝紫橙金
				    if color==1 then color=2
				    elseif color==2 then color=3
				    elseif color==3 then color=4
				    elseif color==4 then color=1
				    end
					local colorBg = CCLoadSprite:call('getSF', "hero_luckdraw_bg"..color..".png")
					if colorBg then
				        self.m_bg[i]:setScale(1.5)
				        self.m_bg[i]:setSpriteFrame(colorBg)
					end

				    -- 添加图标
				    local pic = CCCommonUtilsForLua:call("getIcon", tostring(data.id))
				    if pic then
				        local spr = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
				        if spr then
				            spr:setTag(1)
				            self.m_iconNode[i]:addChild(spr)
				        end
				    end
				    -- 设置名称
				    self.m_name[i]:setString(getLang(CCCommonUtilsForLua:getPropById(tostring(data.id), "name")))
        		end

                -- 活动
                self._nodeAct[i]:setVisible(false)
                if data.activity_type then
                    self._nodeAct[i]:setVisible(true)
                    if data.activity_type == HeroLuckDrawController.TYPE_ACT_LIMIT then
                        self.updateTimeList[i] = tonumber(data.end_time) / 1000
                        self:updateTime()
                    else
                        self._labelAct[i]:setString(HeroLuckDrawController:getActivityLabel(data))
                    end
                end
        	else
        		self.m_nodeCell[i]:setVisible(false)
        	end
        end

    else    --分割线
    	self.ui.m_cellLine:setVisible(false)
        self.ui.m_splitLine:setVisible(true)
        self.ui.m_splitText:setString(getLang(info.title))
    end
end


function HeroLuckdrawRewardPoolCell:onEnter()
    Dprint("HeroLuckdrawRewardPoolCell:onEnter")
   
   self.m_timeScheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false) 
end

function HeroLuckdrawRewardPoolCell:onExit()
    Dprint("HeroLuckdrawRewardPoolCell:onExit")

    if self.m_timeScheduleId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_timeScheduleId)
    end 
end

function HeroLuckdrawRewardPoolCell:updateTime()
    for index, time in pairs(self.updateTimeList) do
        if time > 0 then
            local offset = tonumber(time) - getTimeStamp()
            if offset <= 0 then
                offset = 0
            end
            self._labelAct[index]:setString(format_time(offset))
        end
    end
end

function HeroLuckdrawRewardPoolCell:onClick1( ... )
	if self.info.data[1] == nil then 
		return 
	end
	local heroId = self.info.data[1].id
	local heroInfo = HeroManager.getHeroInfoById(heroId)
	if heroInfo == nil then 
		return 
	end 
    local data =  
    { 
        [1]  =  heroId
    }
    CCSafeNotificationCenter:postNotification("HeroLuckDrawRewardPoolView.close")
    local lua_path = "game.hero.NewUI_v2.HeroMainView"
    local view = Drequire(lua_path):create(heroId, data,true)
    -- PopupViewController:call("goBackPopupView")
    PopupViewController:call("addPopupInView", view)
end
function HeroLuckdrawRewardPoolCell:onClick2( ... )
	if self.info.data[2] == nil then 
		return 
	end
	local heroId = self.info.data[2].id
	local heroInfo = HeroManager.getHeroInfoById(heroId)
	if heroInfo == nil then 
		return 
	end 
    local data =  
    { 
        [1]  =  heroId
    }
    CCSafeNotificationCenter:postNotification("HeroLuckDrawRewardPoolView.close")
    local lua_path = "game.hero.NewUI_v2.HeroMainView"
    local view = Drequire(lua_path):create(heroId, data,true)
    -- PopupViewController:call("goBackPopupView")
    PopupViewController:call("addPopupInView", view)
end
function HeroLuckdrawRewardPoolCell:onClick3( ... )
	if self.info.data[3] == nil then 
		return 
	end
	local heroId = self.info.data[3].id
	local heroInfo = HeroManager.getHeroInfoById(heroId)
	if heroInfo == nil then 
		return 
	end 
    local data =  
    { 
        [1]  =  heroId
    }
    CCSafeNotificationCenter:postNotification("HeroLuckDrawRewardPoolView.close")
    local lua_path = "game.hero.NewUI_v2.HeroMainView"
    local view = Drequire(lua_path):create(heroId, data,true)
    -- PopupViewController:call("goBackPopupView")
    PopupViewController:call("addPopupInView", view)
end

return HeroLuckdrawRewardPoolCell