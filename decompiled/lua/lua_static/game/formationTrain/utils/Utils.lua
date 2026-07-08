-- @Author: yanwei
-- @Date:   2020-06-29 16:14:27
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-10-30 17:15:53
-- 工具类
local Utils = {}
--[[
24小时以上：显示大于24小时
12小时-24小时：显示大于12小时
8小时-12小时：显示大于8小时
4小时-8小时：显示大于4小时
2小时-4小时：显示大于2小时
1小时-2小时：显示大于1小时
1小时以下，半小时以上：显示大于半小时
半小时以下显示：即将到期
]]
function Utils.formatAuctLeftTime( t )
	-- t时间差 单位秒
	if t<0.5*3600 then
		--6000061 	即将到期
		return getLang('6000061')
	elseif t<3600 then
		--6000008 	大于半小时
		return getLang('6000008')
	else
		--6000007 	大于{0}小时
		local h = math.floor(t/3600)
		return getLang('6000007', h)
	end
end

function Utils.getMailTime( time )
	-- 格式化邮件的时间
	local startTime = time/1000
	local nowTime = getTimeStamp()
	local dt = nowTime-startTime

	local timestr = ''
	local timedt = 0
	 if (dt>=24*3600*2) then
        timestr = getDateTime(time,"%Y-%m-%d")
    else 
        if(dt>=24*60*60) then
            timedt =dt/(24*60*60)
            timestr = math.ceil(timedt)
            timestr = timestr..getLang("105592")
        elseif(dt>=60*60) then
            timedt =dt/(60*60)
            timestr = math.ceil(timedt)
            timestr = timestr.._lang("105591")
        elseif(dt>=60) then
            timedt =dt/60
            timestr = math.ceil(timedt)
            timestr = timestr.._lang("105590")
        else
            timestr ="1";
            timestr = timestr.._lang("105590");
        end
        timestr = table.concat({timestr, ' ', _lang("105593")}, '')
    end
    return timestr
end

function Utils.formatDateToTime( strDate )
    -- 把 日期转换为 时间戳
    -- yyyy-mm-dd hh:mm:ss
    local _, _, year, month, day, hour, min, sec = string.find(strDate, "(%d+)-(%d+)-(%d+)%s*[(%d+):(%d+):(%d+)]?")
    return os.time({ year = year,  month = month,  day = day, hour = hour or 0, min = min or 0, sec = sec or 0 })
end

function Utils.reloadData( tv )
    -- 刷新tableview
    local originOffset = tv:getContentOffset()
    local originMinOffSet = tv:minContainerOffset()
    tv:reloadData()
    if originOffset then 
        local maxOffset = tv:maxContainerOffset()
        local minOffset = tv:minContainerOffset()
        local h = minOffset.y-originMinOffSet.y
        originOffset.y = originOffset.y+h
        
        if originOffset.x > maxOffset.x then originOffset.x = maxOffset.x end
        if originOffset.y > maxOffset.y then originOffset.y = maxOffset.y end
        if originOffset.x < minOffset.x then originOffset.x = minOffset.x end
        if originOffset.y < minOffset.y then originOffset.y = minOffset.y end
        
        tv:setContentOffset(originOffset) 
    end
end

function Utils.flyReward( arr )
    -- 奖励展示 arr内容格式{tpe:道具类型，num:要加的数量, param: 参数}
    -- 宽度按80算
    local itemWidth = 100
    local colCount = 6
    local winSize = getWinSize()
    local rowCount = math.ceil(#arr/colCount)
    local startX = (winSize.width-colCount*itemWidth)/2 +itemWidth/2
    local startY = (winSize.height-rowCount*itemWidth)/2 +itemWidth*rowCount-itemWidth/2
    Dprint(rowCount, startX, startY)
    if rowCount == 1 then
        startX = (winSize.width-#arr*itemWidth)/2 +itemWidth/2
    end
    local root = cc.Node:create()
    for i,v in ipairs(arr) do
        local rwdNode = nil
        if v.tpe == 'ftObj' then
            local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
            local owner = {}
            local proxy = cc.CCBProxy:create()
            local nodeccb = CCBReaderLoad('FTListItem', proxy, owner)
            nodeccb:setScale(0.8)
            owner.m_name:setVisible(false)
            FTIconBase:setNormalPros({
                icon = owner.m_icon, 
                bg = owner.m_kuang_bg, 
            }, v.param)
            rwdNode = nodeccb
        elseif v.tpe == 'goods' then
            rwdNode = cc.Node:create()
            local itemId = tonumber(v.param)
            CCCommonUtilsForLua:createGoodsIcon(itemId, rwdNode, cc.size(80, 80))
        end
        local label = cc.Label:create()
        label:setAnchorPoint(cc.p(0.5, 0.5))
        label:setSystemFontSize(20)
        label:setColor(cc.GREEN)
        label:setString(' + '..v.num)
        local nd = cc.Node:create()
        nd:addChild(rwdNode)
        nd:addChild(label)

        local row = math.floor((i-1)/colCount)
        local col = (i-1)%colCount
        local posX = startX+col*itemWidth
        local posY = startY-row*itemWidth
        nd:setPosition(cc.p(posX, posY))
        root:addChild(nd)
    end
    local topLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_POPUP)
    root:setPosition(cc.p(0, 0))
    topLayer:addChild(root)

    root:runAction(cc.Sequence:create(cc.MoveTo:create(1, cc.p(root:getPositionX(), root:getPositionY()+150)), cc.CallFunc:create(function (  )
        root:removeFromParent()
    end)))
end

function Utils.delayBtnEnable( btn, time )
    -- 延迟按钮再次点击
    btn:setEnabled(false)
    local entry = nil
    entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt)
        if entry then
            cc.Director:getInstance():getScheduler():unscheduleScriptEntry(entry)
        end
            btn:setEnabled(true)
    end, time, false)
    btn.delayEntry = entry
end

function Utils.removeDelayBtn( btn )
    -- 移除按钮延迟点击
    btn:setEnabled(true)
    local entry = btn.delayEntry
    if entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(entry)
    end
end

function Utils.GetBytes(char, idx)
    --字符转ASCII码->字节数
   if not char then
      return 0
   end
   local code = string.byte(char, idx)
   if code < 127 then
      return 1
   elseif code <= 223 then
      return 2
   elseif code <= 239 then
      return 3
   elseif code <= 247 then
      return 4
   else
      -- 讲道理不会走到这里^_^
      return 0
   end
end

function Utils.GetStrBytes( str )
    -- 比特数组
    str = str or ''
    local idx = 1
    local res = {}
    while idx<=string.len(str) do
        local bytes = Utils.GetBytes(str, idx)
        res[#res+1] = bytes
        idx = idx+bytes
    end
    return res
end

function Utils.hideName( name )
    -- 只显示名字的 前-位 后-位 用**间隔
    name = name or ''
    local strBytes = Utils.GetStrBytes(name)
    if #strBytes<=2 then
        return name
    end
    local first = string.sub(name, 1, strBytes[1])
    local last = string.sub(name, -strBytes[#strBytes])
    return table.concat({first, '**', last}, '')
end

function Utils.isSpineResReady( skinname,atlasname )
    atlasname = atlasname or ("sk_" .. skinname)
    local fileUtils = cc.FileUtils:getInstance()
    local wpath = fileUtils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = string.format("%s%s.json",dpath,skinname)
    local atlas = string.format("%s%s.atlas",dpath,atlasname)
    return fileUtils:isFileExist(json) and fileUtils:isFileExist(atlas),json,atlas
end

function Utils.createSpine( skinname,actname,atlasname )
    if not skinname then
        return
    end

    local isReady,json,atlas = Utils.isSpineResReady( skinname,atlasname )
    if isReady then
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
            if actname then
                animationObj:setAnimation(0, actname, true) --初始状态都是待机
            end
            return animationObj
        end
    end
end

function Utils.isSpineResReadyLocal( skinname,atlasname )
    atlasname = atlasname or ("sk_" .. skinname)
    local fileUtils = cc.FileUtils:getInstance()
    local json = string.format("%s.json",skinname)
    local atlas = string.format("%s.atlas",atlasname)
    return fileUtils:isFileExist(json) and fileUtils:isFileExist(atlas),json,atlas
end

function Utils.createSpineLocal( skinname,actname,atlasname )
    if not skinname then
        return
    end

    local isReady,json,atlas = Utils.isSpineResReadyLocal( skinname,atlasname )
    if isReady then
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
            if actname then
                animationObj:setAnimation(0, actname, true) --初始状态都是待机
            end
            return animationObj
        end
    end
end

function Utils.createLocalParticle(particleName)
   -- local rootPath ="particle"
    --粒子
    local plistPath = string.format("particle/%s.plist", particleName)
    local particle = ParticleController:call("createParticleForLua", plistPath)
    return particle
end

function Utils.createParticle(particleName)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    --粒子
    local plistPath = string.format("%sskinparticle/%s.plist", rootPath, particleName)
    local particle = ParticleController:call("createParticleForLua", plistPath)
    return particle
end

function Utils.createMultiColTableView( params )
    --创建多列Tableview
    local parent = params.parent --父节点
    local owner = params.owner --拥有者
    local direction = params.direction or cc.SCROLLVIEW_DIRECTION_VERTICAL
	local delegate = {
		gridAtIndex = function ( tab, idx )
			return owner:gridAtIndex(tab, idx)
		end,
		numberOfCellsInTableView = function ( tab )
			return owner:numberOfCellsInTableView(tab)
		end,
		numberOfGridsInCell = function ( tab )
			return owner:numberOfGridsInCell(tab)
		end,
		gridSizeForTable = function ( tab, idx )
			return owner:gridSizeForTable(tab, idx)
		end
	}
	if owner.scrollViewDidGrid then
		delegate.scrollViewDidScroll = function(tab)
			return owner:scrollViewDidGrid(tab)
		end
	end
	local contenSize = parent:getContentSize()
    local tableView = require("game.utility.TableViewMultiCol").new(contenSize)
    tableView:setDelegate(delegate)
    tableView:setDirection(direction)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    parent:addChild(tableView)
    return tableView
end

function Utils.createMultiColTableViewWithDelegate( params )
    --创建多列Tableview
    local parent = params.parent --父节点
    local owner = params.owner --拥有者
    local direction = params.direction or cc.SCROLLVIEW_DIRECTION_VERTICAL
    local delegate = params.delegate

	local contenSize = parent:getContentSize()
    local tableView = require("game.utility.TableViewMultiCol").new(contenSize)
    tableView:setDelegate(delegate)
    tableView:setDirection(direction)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    parent:addChild(tableView)
    return tableView
end


function Utils.createTableView(params)
    --创建Tableview
    local parent = params.parent --父节点
    local owner = params.owner --拥有者
    local direction = params.direction or cc.SCROLLVIEW_DIRECTION_VERTICAL
    local cellTouch = params.cellTouch

    local tableView = cc.TableView:create(parent:getContentSize())
    tableView:setDirection(direction)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return owner:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return owner:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab) return owner:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    if cellTouch then
        tableView:registerScriptHandler(function(tab, cell) return owner:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
    end
    parent:addChild(tableView)
    return tableView
end

function Utils.getItemNum( itemId )
	itemId = atoi(itemId)
    local count = 0
    local tinfo = nil
    if itemId > 0 then
        tinfo = ToolController:call("getToolInfoForLua", itemId)
        if tinfo == nil then
            return count
        end
        count = tinfo:call("getCNT")
    end
    return count, tinfo
end

function Utils.createScrollView( parent, direction )
	--创建详情的滑动
	local viewSize = parent:getContentSize();
	local scrollView = CCScrollView:create(viewSize)
    scrollView:setDirection(direction or kCCScrollViewDirectionVertical)
    scrollView:setDelegate()
    parent:addChild(scrollView)
    return scrollView
end

function Utils.reloadScrollView(sv)
    local viewSize = sv:getViewSize()
    local contentSize = sv:getContentSize()
    sv:setContentOffset(cc.p(0, viewSize.height-contentSize.height))
end

function Utils.drawDottedLine(params)
    -- 画虚线
    local parent = params.parent
    local startPos = params.startPos
    local endPos = params.endPos
    local lineWidth = params.lineWidth
    local lineColor = params.lineColor
    local len = params.len
    local normal = cc.pSub(endPos, startPos)
    normal = cc.pNormalize(normal)
    local p = startPos
    local show = true
    local maxLen =  cc.pGetLengthSq(cc.pSub(endPos, startPos))
    while cc.pGetLengthSq(cc.pSub(p, startPos))<maxLen do
        local p2 = cc.pAdd(p, cc.pMul(normal, len))
        if cc.pGetLengthSq(cc.pSub(p2, startPos))>=maxLen then
            p2 = endPos
        end
        if show then
            local draw = cc.DrawNode:create()
            parent:addChild(draw)
            draw:drawSegment(p, p2, lineWidth,lineColor)
        end
        show = not show
        p = cc.pAdd(p, cc.pMul(normal, len))
    end

end

return Utils