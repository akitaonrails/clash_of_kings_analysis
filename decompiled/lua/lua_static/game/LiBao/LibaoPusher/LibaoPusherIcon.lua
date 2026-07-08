-- @Author: tangwen
-- @Date:   2019-11-19 16:19:45
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-02-05 16:25:34

local superClass = require("game.CommonPopup.UiCompoentIcon")
local LibaoPusherIcon = class("LibaoPusherIcon",superClass)

function LibaoPusherIcon.create(iconSize, contentSize)
    local view = LibaoPusherIcon.new()
    view.m_group_name = "default"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function LibaoPusherIcon.getEvent()
    local iconEv = LibaoPusherIcon.m_iconEv
    if not iconEv then
        iconEv = utils.getEventClass(  ):create()
        LibaoPusherIcon.m_iconEv = iconEv
    end
    return iconEv
end

function LibaoPusherIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self.v_isOpen = false

    self.m_touchBtn = utils.makeControlBtn( {"blankFrame.png",iconSize}, handler(self,self.onBtnClick) )
    self:addChild(self.m_touchBtn)
    self.m_touchBtn:setPosition( cc.p(iconSize.width/2,iconSize.height/2) )

	local t_name = cc.LabelTTF:create("", "Helvetica", 16)
    t_name:setPosition(cc.p(iconSize.width/2, 2))
    t_name:setAnchorPoint( cc.p(0.5,0) )
    self:addChild(t_name,2)
    self.m_cd_label = t_name

    self.m_cd_bg = utils.attachBgToLabel( t_name,nil,nil,0 )

  	local endTime = self:getMgrIns():getGroupShortestEndTime(self.m_group_name)
    self.m_cdComp = utils.attachCDForLabel( t_name, endTime, {{func=handler(self,self.handleToNextIcon)}} )

	self:refreshUI()
	return true
end

function LibaoPusherIcon:handleToNextIcon(  )
    local next_cd = self:getMgrIns():getGroupShortestEndTime(self.m_group_name)
    if next_cd and self.m_cdComp then
        self.m_cdComp:reset(tonumber(next_cd))

        self:destoryImplIcon()
        self:refreshUI()
    else
        if LibaoPusherIcon.getEvent():hasObserver() then
            LibaoPusherIcon.getEvent():emit({act="destroy",node=self})
        else
            self:getMgrIns():tryDestroyIcon(self.m_group_name)
        end
    end
end

function LibaoPusherIcon:replaceGroup( group_name )
    self.m_group_name = group_name
    self.m_cdComp:onCleanup()

    local endTime = self:getMgrIns():getGroupShortestEndTime(self.m_group_name)
    self.m_cdComp:reset(endTime)

    self:destoryImplIcon()
    self:refreshUI()
end

function LibaoPusherIcon:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.LiBao.LibaoPusher.LibaoPusherMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function LibaoPusherIcon:refreshUI()
	self:setVisible(true)
	self:getImplIcon()

    self.m_toggleUis = self.m_toggleUis or {{self.m_icon,self.m_cd_label,self.m_cd_bg}}
    self.m_toggleUis[1][1] = self.m_icon
end

function LibaoPusherIcon:destoryImplIcon(  )
	local icon = self.m_icon
	if icon then
		icon:removeFromParent( true )
		self.m_icon = nil
	end
end

function LibaoPusherIcon:getImplIcon(  )
	local icon = self.m_icon
	if not icon then
		local libao_data = self:getMgrIns():getGroupLibao(self.m_group_name)
		if not table.isNilOrEmpty( libao_data ) then
		    icon = Drequire("game.LiBao.LibaoExchangeCommonIcon").createByGiftList(libao_data)
		    self:addChild(icon)
		    local iconSize = self.m_iconSize
			icon:setPosition(cc.p(iconSize.width*0.5, iconSize.height*0.5))

            local ts1 = self:getContentSize(  )
            local ts2 = icon.m_ani1Layer:getContentSize(  )
            local t_scale = utils.sizeAdaptTo(ts2,ts1)
            icon.m_ani1Layer:setScale( t_scale )
            local rs = (ts1.width - ts2.width * t_scale) / 2
            icon.m_ani1Layer:setPosition(cc.p(- self.m_iconSize.width/2 + rs, - self.m_iconSize.height/2))
            if icon.m_default_icon then
                local px,py = icon.m_animationObj:getPosition(  )
                icon.m_animationObj:setPosition( cc.p(px - 5,py + 20) )
            end
		    self.m_icon = icon
        else
            cclog("no need get getImplIcon,,,,")
	    end
	end
	return icon
end

function LibaoPusherIcon:touchEvent()
	-- self:getMgrIns():showPushView(self.m_group_name)
end

function LibaoPusherIcon:onBtnClick( sender )
    self:getMgrIns():showPushView(self.m_group_name)
end

function LibaoPusherIcon:onSceneChanged(sceneId)
	self.v_isOpen = FunOpenController:isOpen(FUN_ICON_UI_Gift)
	if self.v_isOpen and self:isVisible() == false then
		self:refreshUI()
	end
end

function LibaoPusherIcon:getScrollView( rewardInfo,ui_cfg )
    local viewSize_W = self.m_iconSize.width
    local viewSize_H = self.m_iconSize.height

    local viewSize = cc.size(viewSize_W,viewSize_H)

    local tn = cc.ScrollView:create()
    tn:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tn:setClippingToBounds(true)
    tn:setBounceable(true)

    tn:setViewSize(viewSize)
    tn:setContentSize(viewSize)
    tn:setAnchorPoint( cc.p(0.5,1) )
    return tn
end

function LibaoPusherIcon:getJumpoutNode(  )
    local jumpOutNode = self.m_jumpOutNode
    if not jumpOutNode then
        local jumpout_class = Drequire('utils.jumpOutNode')
        jumpOutNode = jumpout_class:create(nil,jumpout_class.getDirectionIndex().Top2Down,self.m_iconSize)
        -- jumpOutNode:setDebugEnable(true)
        jumpOutNode:setPosition( cc.p(self.m_iconSize.width/2,self.m_iconSize.height) )
        self.m_jumpOutNode = jumpOutNode
    end
    return jumpOutNode
end

function LibaoPusherIcon:makeIcon( fileData, iconSize, contentSize )
    iconSize = iconSize or self.m_iconSize
    contentSize = contentSize or self.m_iconSize
    local view = nil

    view = Drequire(fileData.iconNameSub or fileData.iconName).create(iconSize, contentSize)
    view.m_fileData = fileData

    if view then
        registerNodeEventHandler(view)
        -- MyPrint('UiCompoentLuaLayer:reLoadIconTbl icon', fileData.iconName)
        view.iconType = fileData.iconType
        view.iconName = fileData.iconName
        view.guide = fileData.guide
        view.order = fileData.order
        view:setAnchorPoint(cc.p(0.5, 0))
    else
        -- dump(fileData, "iconListFileTbl file  create error")
    end
    return view
end

-- only first create icon will handle this event
function LibaoPusherIcon:onIconEvent( tbl )
	repeat
        if table.isNilOrEmpty( tbl ) or table.isNilOrEmpty( tbl.icon_cfg ) then
            break
        end

        if string.isNilOrEmpty(tbl.eventType) and tbl.icon_cfg.iconType ~= 6 then
            break
        end

        if string.isNilOrEmpty(tbl.icon_cfg.group_name) then
            break
        end

        if tbl.eventType == "create" then
            if not table.isNilOrEmpty( tbl.icon_cfg ) and not self:findIcon(tbl.icon_cfg) then
                local jumpOutNode = self:getJumpoutNode()
                self:addChild(jumpOutNode)
                jumpOutNode:setVisible( false )
                -- insert first libao icon
                if table.isNilOrEmpty( jumpOutNode:getNodesArr() ) then
                    jumpOutNode:addNode(self:makeIcon(self.m_fileData))
                    self.m_toggleUis[2] = {jumpOutNode}
                end
                

                local tView = self:makeIcon(tbl.icon_cfg)
                if tView then
                    jumpOutNode:addNode(tView)

                    table.insert(self.m_fileDataArr,tView.m_fileData)

                end

                -- create close flag
                local cf = self:createCloseFlag()
                cf:setVisible( #jumpOutNode:getNodesArr() > 1 )

                if not self.m_hadlistenRemoveIcon then
                    self.m_hadlistenRemoveIcon = true
                    LibaoPusherIcon.getEvent():add(self.handleRemoveIcon,self)
                end
            end
            break
        end
    until true
end

function LibaoPusherIcon:handleRemoveIcon( tbl )
    local ev_name,nodeIns = tbl.act,tbl.node

    local iconNameSub = nodeIns.m_fileData.iconNameSub
    -- remove from container
    local nodes_arr = self.m_jumpOutNode:getNodesArr()
    local findOne = table.find( nodes_arr, function ( cur )
        return cur.m_fileData.iconNameSub == iconNameSub
    end )
    if findOne then
        local _,findIdx = table.find( self.m_fileDataArr, function ( cur )
            return cur.iconNameSub == findOne.m_fileData.iconNameSub
        end )
        if findIdx then
            table.remove( self.m_fileDataArr, findIdx )
        end
        self.m_jumpOutNode:removeNode(findOne)
    end

    cclog("handleRemoveIcon after remove %s",#nodes_arr)

    if self.m_jumpOutNode:isEmpty() then
        self.m_hadlistenRemoveIcon = nil
        LibaoPusherIcon.getEvent():remove(self.handleRemoveIcon,self)

        self:getMgrIns():tryDestroyIcon(self.m_group_name)
    else
        local is_self = nodeIns == self

        local list_first_one = nodes_arr[1]
        self:replaceGroup(list_first_one.m_fileData.group_name)

        if #nodes_arr == 1 then
            self:toggleOpenIcons(false)
            self.m_closeFlag:setVisible( false )
        end
    end
end

function LibaoPusherIcon:getJumpoutTime(  )
    return 0.8
end

function LibaoPusherIcon:createCloseFlag(  )
    local closeFlag = self.m_closeFlag
    if not closeFlag then
        closeFlag = utils.makeControlBtn({"panel_close_btn.png",cc.size(47,46)},function (  )
            self:toggleOpenIcons(not not not self.m_toggleState)
        end)
        closeFlag:setSwallowsTouches( false )
        -- utils.getSafeSprite( "panel_close_btn.png", "panel_close_btn.png" )
        self.m_closeFlag = closeFlag

        self:addChild(closeFlag)
        closeFlag:setRotation(-45)
        closeFlag:setPosition( cc.p(80,80) )
    end
    return closeFlag
end

function LibaoPusherIcon:toggleOpenIcons( isOpen )
    if not self.m_jumpOutNode then
        return
    end

    if self.m_jumpOutNode:isInMoving() then
        return
    end

    self.m_toggleState = isOpen


    local jp_dt = self:getJumpoutTime()
    if self.m_closeFlag then
        self.m_closeFlag:runAction(cc.RotateTo:create(jp_dt,isOpen and 0 or -45))
    end

    if isOpen then
        for _,v in ipairs(self.m_toggleUis[1]) do
            v:setVisible( false )
        end
        self.m_jumpOutNode:setShow(true,jp_dt)
    else
        self.m_jumpOutNode:setShow(false,jp_dt,function (  )
            for _,v in ipairs(self.m_toggleUis[1]) do
                v:setVisible( true )
            end
        end)
    end
end

function LibaoPusherIcon:findIcon( tbl )
	if table.isNilOrEmpty( tbl ) then
        return
    end

    if string.isNilOrEmpty( tbl.iconNameSub ) then
        return
    end

    local r = self.m_fileDataArr

    local iconNameSub = tbl.iconNameSub
    local findInfo,findidx = table.find(r,function ( cur )
        return cur.iconNameSub == iconNameSub
    end)
    return findInfo,findidx,r
end

function LibaoPusherIcon:tryListenEvent(  )
	self.m_hadListen = true
	self.m_fileDataArr = {self.m_fileData}
	UiCompoentControoller.getIconEvent():add(self.onIconEvent,self)
    self:getMgrIns():getAfterBuyEvent():add(self.handleToNextIcon,self)
end

function LibaoPusherIcon:onCleanup(  )
	if self.m_cdComp then
		self.m_cdComp:onCleanup()
	end

	if self.m_hadListen then
		UiCompoentControoller.getIconEvent():remove(self.onIconEvent,self)
        self:getMgrIns():getAfterBuyEvent():remove(self.handleToNextIcon,self)
	end

    if self.m_hadlistenRemoveIcon then
        LibaoPusherIcon.getEvent():remove(self.handleRemoveIcon,self)
    end
end

return LibaoPusherIcon