<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<html>
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>数据分析中心</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/bootstrap.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/AdminLTE.css">
    <script src="${pageContext.request.contextPath}/js/jquery.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/bootstrap.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/echarts@5.4.3/dist/echarts.min.js"></script>
    <style>
        .stat-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 10px;
            padding: 20px;
            color: white;
            margin-bottom: 20px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }
        .stat-card.green { background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%);
        }
        .stat-card.orange { background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
        }
        .stat-card.blue { background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
        }
        .stat-card h3 { margin: 0; font-size: 32px; font-weight: bold;
        }
        .stat-card p { margin: 5px 0 0; opacity: 0.9;
        }

        .chart-box {
            background: white;
            border-radius: 10px;
            padding: 15px;
            margin-bottom: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.08);
        }
        .chart-box .box-header {
            padding-bottom: 10px;
            border-bottom: 1px solid #eee;
            margin-bottom: 15px;
        }
        .chart-box .box-title {
            font-size: 16px;
            font-weight: 600;
            color: #333;
        }
        .chart-container {
            height: 300px;
            width: 100%;
        }
        .chart-container.large {
            height: 400px;
        }

        .date-filter {
            background: white;
            padding: 15px;
            border-radius: 10px;
            margin-bottom: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.08);
        }
        .date-filter label {
            margin-right: 10px;
            font-weight: normal;
        }
        .date-filter input[type="date"] {
            padding: 5px 10px;
            border: 1px solid #ddd;
            border-radius: 4px;
            margin-right: 15px;
        }

        .export-btn {
            margin-left: 10px;
        }

        .tab-content {
            padding-top: 20px;
        }

        .nav-tabs > li > a {
            border-radius: 5px 5px 0 0;
            color: #555;
        }
        .nav-tabs > li.active > a {
            background-color: #3c8dbc;
            color: white;
            border-color: #3c8dbc;
        }

        .table-responsive {
            max-height: 400px;
            overflow-y: auto;
        }
        .table th {
            position: sticky;
            top: 0;
            background: #f5f5f5;
            z-index: 10;
        }

        .loading-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(255,255,255,0.8);
            display: flex;
            justify-content: center;
            align-items: center;
            z-index: 100;
        }
        .loading-overlay.hidden { display: none;
        }

        .admin-only { display: none;
        }
        .user-visible { display: block;
        }

        .refresh-btn {
            cursor: pointer;
            color: #3c8dbc;
        }
        .refresh-btn:hover {
            color: #2579a9;
        }
    </style>
</head>
<body class="hold-transition skin-green sidebar-mini">

<section class="content-header">
    <h1>
        数据分析中心
        <small>图书借阅数据可视化分析</small>
    </h1>
</section>

<section class="content">
    <div class="row" id="overviewCards">
        <div class="col-md-3 col-sm-6">
            <div class="stat-card">
                <h3 id="totalBooks">-</h3>
               
                <p>图书总数</p>
            </div>
        </div>
        <div class="col-md-3 col-sm-6">
            <div class="stat-card green">
                <h3 id="totalBorrowCount">-</h3>
                <p>累计借阅次数</p>
            </div>
        </div>
  
        <div class="col-md-3 col-sm-6">
            <div class="stat-card orange">
                <h3 id="activeUserCount">-</h3>
                <p>活跃用户数</p>
            </div>
        </div>
        <div class="col-md-3 col-sm-6">
            <div class="stat-card blue">
 
                <h3 id="currentBorrowedCount">-</h3>
                <p>当前借阅中</p>
            </div>
        </div>
    </div>

    <div class="date-filter">
        <div class="row">
            <div class="col-md-8">
           
                <label>开始日期:</label>
                <input type="date" id="startDate">
                <label>结束日期:</label>
                <input type="date" id="endDate">
                <button class="btn btn-primary btn-sm" onclick="refreshAllCharts()">
                    <i class="fa fa-search"></i> 
 查询
                </button>
                <button class="btn btn-default btn-sm" onclick="resetDateFilter()">
                    <i class="fa fa-refresh"></i> 重置
                </button>
            </div>
            <div 
 class="col-md-4 text-right">
                <span class="text-muted">当前用户角色: </span>
                <span class="label ${userRole == 'ADMIN' ?
 'label-danger' : 'label-info'}" id="userRoleLabel">
                    ${userRole == 'ADMIN' ? '管理员' : '普通用户'}
                </span>
            </div>
        </div>
    </div>

    <ul class="nav nav-tabs" role="tablist">
        <li role="presentation" class="active">
        
            <a href="#tab-overview" data-toggle="tab">借阅趋势</a>
        </li>
        <li role="presentation">
            <a href="#tab-status" data-toggle="tab">图书状态</a>
        </li>
        <li role="presentation">
            <a href="#tab-tags" data-toggle="tab">标签分析</a>
        </li>
        <li role="presentation">
            <a href="#tab-users" data-toggle="tab">用户分析</a>
 
        </li>
        <li role="presentation" class="admin-only">
            <a href="#tab-press" data-toggle="tab">出版社分析</a>
        </li>
        <li role="presentation" class="admin-only">
            <a href="#tab-overdue" data-toggle="tab">逾期统计</a>
        </li>
    </ul>

    <div class="tab-content">
        <div 
 role="tabpanel" class="tab-pane active" id="tab-overview">
            <div class="row">
                <div class="col-md-12">
                    <div class="chart-box">
                        <div class="box-header">
                     
                            <h4 class="box-title">每日借阅趋势</h4>
                            <div class="pull-right">
                                <button class="btn btn-xs btn-success export-btn" onclick="exportData('dailyBorrow')">
                          
                                    <i class="fa fa-download"></i> 导出CSV
                                </button>
                            </div>
                        </div>
   
                        <div id="dailyBorrowChart" class="chart-container large"></div>
                    </div>
                </div>
            </div>
            <div class="row admin-only">
              
                <div class="col-md-6">
                    <div class="chart-box">
                        <div class="box-header">
                            <h4 class="box-title">借阅高峰期（按星期）</h4>
                      
                        </div>
                        <div id="weekdayPeakChart" class="chart-container"></div>
                    </div>
                </div>
                <div class="col-md-6">
                   
                    <div class="chart-box">
                        <div class="box-header">
                            <h4 class="box-title">月度借阅统计</h4>
                        </div>
                    
                        <div id="monthlyChart" class="chart-container"></div>
                    </div>
                </div>
            </div>
        </div>

        <div role="tabpanel" class="tab-pane" id="tab-status">
            <div class="row">
   
                <div class="col-md-6">
                    <div class="chart-box">
                        <div class="box-header">
                            <h4 class="box-title">图书状态分布</h4>
           
                            <div class="pull-right">
                                <button class="btn btn-xs btn-success export-btn" onclick="exportData('bookStatus')">
                                    <i class="fa fa-download"></i> 导出CSV
      
                                </button>
                            </div>
                        </div>
                      
                        <div id="bookStatusChart" class="chart-container"></div>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="chart-box">
                      
                        <div class="box-header">
                            <h4 class="box-title">状态详情</h4>
                        </div>
                        <div class="table-responsive">
                   
                            <table class="table table-striped table-hover" id="bookStatusTable">
                                <thead>
                                    <tr>
                   
                                        <th>状态</th>
                                        <th>数量</th>
                                       
                                        <th>占比</th>
                                    </tr>
                                </thead>
                               
                                <tbody></tbody>
                            </table>
                        </div>
                    </div>
                </div>
           
            </div>
        </div>

        <div role="tabpanel" class="tab-pane" id="tab-tags">
            <div class="row">
                <div class="col-md-8">
                    <div class="chart-box">
                  
                        <div class="box-header">
                            <h4 class="box-title">标签类型借阅统计</h4>
                            <div class="pull-right">
                                <button class="btn btn-xs 
 btn-success export-btn" onclick="exportData('tagBorrow')">
                                    <i class="fa fa-download"></i> 导出CSV
                                </button>
                           
                            </div>
                        </div>
                        <div id="tagBorrowChart" class="chart-container large"></div>
                    </div>
                </div>
            
                <div class="col-md-4">
                    <div class="chart-box">
                        <div class="box-header">
                            <h4 class="box-title">热门标签排行</h4>
                    
                        </div>
                        <div class="table-responsive">
                            <table class="table table-striped" id="tagRankTable">
                                <thead>
        
                                    <tr>
                                        <th>排名</th>
                                
                                        <th>标签</th>
                                        <th>借阅次数</th>
                                    </tr>
                
                                </thead>
                                <tbody></tbody>
                            </table>
                        
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div role="tabpanel" class="tab-pane" id="tab-users">
            <div class="row">
         
                <div class="col-md-7">
                    <div class="chart-box">
                        <div class="box-header">
                            <h4 class="box-title">用户借阅频次分布</h4>
                 
                            <div class="pull-right">
                                <button class="btn btn-xs btn-success export-btn" onclick="exportData('userBorrow')">
                                    <i class="fa fa-download"></i> 导出CSV
            
                            </button>
                            </div>
                        </div>
                        <div id="userBorrowChart" class="chart-container large"></div>
 
                    </div>
                </div>
                <div class="col-md-5">
                    <div class="chart-box">
                        <div class="box-header">
  
                            <h4 class="box-title">用户借阅详情</h4>
                        </div>
                        <div class="table-responsive">
                        
                            <table class="table table-striped table-hover" id="userBorrowTable">
                                <thead>
                                    <tr>
                        
                                        <th>用户名</th>
                                        <th>累计借阅</th>
                                        <th>平均时长(天)</th>
    
                                        <th>当前借阅</th>
                                    </tr>
                            
                                </thead>
                                <tbody></tbody>
                            </table>
                        </div>
            
                        </div>
                </div>
            </div>
        </div>

        <div role="tabpanel" class="tab-pane" id="tab-press">
            <div class="row">
                <div class="col-md-8">
  
                    <div class="chart-box">
                        <div class="box-header">
                            <h4 class="box-title">出版社借阅统计</h4>
                           
                            <div class="pull-right">
                                <button class="btn btn-xs btn-success export-btn" onclick="exportData('pressBorrow')">
                                    <i class="fa fa-download"></i> 导出CSV
                      
                            </button>
                            </div>
                        </div>
                        <div id="pressBorrowChart" class="chart-container large"></div>
           
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="chart-box">
                        <div class="box-header">
            
                            <h4 class="box-title">出版社借阅排行</h4>
                        </div>
                        <div class="table-responsive">
                            <table class="table table-striped" id="pressRankTable">
   
                                <thead>
                                    <tr>
                                   
                                        <th>出版社</th>
                                        <th>图书数</th>
                                        <th>借阅次数</th>
               
                                        <th>效率</th>
                                    </tr>
                                </thead>
       
                                <tbody></tbody>
                            </table>
                        </div>
                    </div>
   
                </div>
            </div>
        </div>

        <div role="tabpanel" class="tab-pane" id="tab-overdue">
            <div class="row">
                <div class="col-md-12">
             
                    <div class="chart-box">
                        <div class="box-header">
                            <h4 class="box-title">当前逾期图书列表</h4>
                            <div class="pull-right">
         
                                <button class="btn btn-xs btn-success export-btn" onclick="exportData('overdueBooks')">
                                    <i class="fa fa-download"></i> 导出CSV
                                </button>
 
                                <button class="btn btn-xs btn-default" onclick="loadOverdueBooks()">
                                    <i class="fa fa-refresh"></i> 刷新
                          
                            </button>
                            </div>
                        </div>
                        <div class="table-responsive">
                 
                            <table class="table table-striped table-hover" id="overdueTable">
                                <thead>
                                    <tr>
                 
                                        <th>图书名称</th>
                                        <th>ISBN</th>
                                     
                                        <th>借阅人</th>
                                        <th>借阅时间</th>
                                        <th>预计归还</th>
                 
                                        <th>逾期天数</th>
                                        <th>状态</th>
                                    </tr>
 
                                </thead>
                                <tbody></tbody>
                            </table>
         
                        </div>
                        <div id="overdueEmpty" class="text-center text-muted" style="padding: 30px;
 display: none;">
                            <i class="fa fa-check-circle fa-3x"></i>
                            <p style="margin-top: 10px;">太棒了！当前没有逾期图书</p>
                        </div>
              
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<script>
    var contextPath = '${pageContext.request.contextPath}';
    var userRole = '${userRole}';
    var userName = '${userName}';

    // ECharts实例
    var dailyBorrowChart, bookStatusChart, tagBorrowChart, userBorrowChart;
    var weekdayPeakChart, monthlyChart, pressBorrowChart;

    $(document).ready(function() {
        
 // 设置默认日期范围（最近30天）
        var today = new Date();
        var thirtyDaysAgo = new Date();
        thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

        $('#endDate').val(formatDate(today));
        $('#startDate').val(formatDate(thirtyDaysAgo));

        // 根据角色显示/隐藏内容
        if (userRole === 'ADMIN') {
            $('.admin-only').show();
        }

        // 初始化图表
        initCharts();
 // 加载数据
        loadOverviewData();
        refreshAllCharts();
 // 监听Tab切换，延迟resize图表
        $('a[data-toggle="tab"]').on('shown.bs.tab', function(e) {
            setTimeout(function() {
                resizeAllCharts();
            }, 100);
        });
 // 窗口大小改变时重新调整图表大小
        $(window).resize(function() {
            resizeAllCharts();
        });
    });

    function formatDate(date) {
        var year = date.getFullYear();
 var month = String(date.getMonth() + 1).padStart(2, '0');
        var day = String(date.getDate()).padStart(2, '0');
 return year + '-' + month + '-' + day;
    }

    function initCharts() {
        // 每日借阅趋势图
        dailyBorrowChart = echarts.init(document.getElementById('dailyBorrowChart'));
 // 图书状态饼图
        bookStatusChart = echarts.init(document.getElementById('bookStatusChart'));
 // 标签借阅柱状图
        tagBorrowChart = echarts.init(document.getElementById('tagBorrowChart'));
 // 用户借阅图
        userBorrowChart = echarts.init(document.getElementById('userBorrowChart'));
 if (userRole === 'ADMIN') {
            // 星期高峰图
            weekdayPeakChart = echarts.init(document.getElementById('weekdayPeakChart'));
 // 月度统计图
            monthlyChart = echarts.init(document.getElementById('monthlyChart'));
 // 出版社借阅图
            pressBorrowChart = echarts.init(document.getElementById('pressBorrowChart'));
 }
    }

    function resizeAllCharts() {
        if (dailyBorrowChart) dailyBorrowChart.resize();
 if (bookStatusChart) bookStatusChart.resize();
        if (tagBorrowChart) tagBorrowChart.resize();
        if (userBorrowChart) userBorrowChart.resize();
        if (weekdayPeakChart) weekdayPeakChart.resize();
        if (monthlyChart) monthlyChart.resize();
        if (pressBorrowChart) pressBorrowChart.resize();
    }

    function loadOverviewData() {
        $.ajax({
            url: contextPath + '/statistics/overview',
            type: 'GET',
            success: function(result) {
                if (result.success) {
                    var data = result.data;
   
                    $('#totalBooks').text(data.totalBooks || 0);
                    $('#totalBorrowCount').text(data.totalBorrowCount || 0);
                    $('#activeUserCount').text(data.activeUserCount || 0);
                    $('#currentBorrowedCount').text(data.currentBorrowedCount || 0);
               
                }
            }
        });
    }

    function refreshAllCharts() {
        var startDate = $('#startDate').val();
 var endDate = $('#endDate').val();

        loadDailyBorrowChart(startDate, endDate);
        loadBookStatusChart();
        loadTagBorrowChart();
        loadUserBorrowChart();

        if (userRole === 'ADMIN') {
            loadWeekdayPeakChart();
 loadMonthlyChart();
            loadPressBorrowChart();
            loadOverdueBooks();
        }
    }

    function resetDateFilter() {
        var today = new Date();
 var thirtyDaysAgo = new Date();
        thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

        $('#endDate').val(formatDate(today));
        $('#startDate').val(formatDate(thirtyDaysAgo));

        refreshAllCharts();
    }

    // 每日借阅趋势
    function loadDailyBorrowChart(startDate, endDate) {
        $.ajax({
            url: contextPath + '/statistics/dailyBorrow',
            type: 'GET',
            data: { startDate: startDate, endDate: endDate },
            success: function(result) {
                if (result.success && result.data) 
 {
                    var dates = result.data.map(function(item) { return item.statDate; });
                    var counts = result.data.map(function(item) { return item.borrowCount; });

                    var option = {
                       
                        tooltip: {
                            trigger: 'axis',
                            formatter: '{b}<br/>借阅次数: {c}'
                        },
               
                        grid: {
                            left: '3%',
                            right: '4%',
                            bottom: '3%',
   
                            containLabel: true
                        },
                        xAxis: {
                         
                            type: 'category',
                            boundaryGap: false,
                            data: dates,
                            axisLabel: {
         
                                rotate: 45
                            }
                        },
                        
                        yAxis: {
                            type: 'value',
                            name: '借阅次数'
                        },
                 
                        series: [{
                            name: '借阅次数',
                            type: 'line',
                            smooth: true,
     
                            data: counts,
                            areaStyle: {
                                color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [{
         
                                    offset: 0,
                                    color: 'rgba(60, 141, 188, 0.8)'
                                
                                }, {
                                    offset: 1,
                                    color: 'rgba(60, 141, 188, 0.1)'
                      
                                }])
                            },
                            lineStyle: {
                                color: 
 '#3c8dbc',
                                width: 2
                            },
                            itemStyle: {
          
                                color: '#3c8dbc'
                            },
                            markPoint: {
                    
                                data: [
                                    {type: 'max', name: '最大值'},
                                    {type: 'min', name: '最小值'}
         
                                ]
                            },
                            markLine: {
                    
                                data: [
                                    {type: 'average', name: '平均值'}
                                ]
                
                            }
                        }]
                    };
 dailyBorrowChart.setOption(option);
                }
            }
        });
    }

    // 图书状态分布
    function loadBookStatusChart() {
        $.ajax({
            url: contextPath + '/statistics/bookStatus',
            type: 'GET',
            success: function(result) {
                if (result.success && result.data) {
                   
                    var data = result.data.map(function(item) {
                        return { name: item.statusName, value: item.bookCount };
                    });

                    var option = {
                      
                        tooltip: {
                            trigger: 'item',
                            formatter: '{b}: {c} ({d}%)'
                        },
             
                        legend: {
                            orient: 'vertical',
                            left: 'left'
                        },
      
                        series: [{
                            type: 'pie',
                            radius: ['40%', '70%'],
                      
                            avoidLabelOverlap: false,
                            itemStyle: {
                                borderRadius: 10,
                               
                                borderColor: '#fff',
                                borderWidth: 2
                            },
                            label: {
        
                                show: true,
                                formatter: '{b}: {d}%'
                            },
             
                            emphasis: {
                                label: {
                                    show: true,
              
                                    fontSize: 16,
                                    fontWeight: 'bold'
                                }
        
                            },
                            data: data,
                            color: ['#00a65a', '#f39c12', '#00c0ef', '#dd4b39']
                   
                      }]
                    };
 bookStatusChart.setOption(option);

                    // 更新表格
                    var tbody = $('#bookStatusTable tbody');
 tbody.empty();
                    result.data.forEach(function(item) {
                        tbody.append('<tr><td>' + item.statusName + '</td><td>' +
                            item.bookCount + '</td><td>' + item.percentage + '%</td></tr>');
                    });
                }
            }
        });
    }

    // 标签借阅统计
    function loadTagBorrowChart() {
        $.ajax({
            url: contextPath + '/statistics/tagBorrow',
            type: 'GET',
            success: function(result) {
                if (result.success && result.data) {
                   
                    var tags = result.data.map(function(item) { return item.tagTypeName; });
                    var bookCounts = result.data.map(function(item) { return item.bookCount; });
                    var borrowCounts = result.data.map(function(item) { return item.borrowCount; });

                    var option = {
               
                        tooltip: {
                            trigger: 'axis',
                            axisPointer: { type: 'shadow' }
                        },
     
                        legend: {
                            data: ['图书数量', '借阅次数']
                        },
                        grid: {
 
                            left: '3%',
                            right: '4%',
                            bottom: '15%',
              
                            containLabel: true
                        },
                        xAxis: {
                            type: 'category',
       
                            data: tags,
                            axisLabel: {
                                rotate: 30,
                
                                interval: 0
                            }
                        },
                        yAxis: {
      
                            type: 'value'
                        },
                        series: [
                            
                            {
                                name: '图书数量',
                                type: 'bar',
                                data: bookCounts,
 
                                itemStyle: { color: '#3c8dbc' }
                            },
                            {
         
                                name: '借阅次数',
                                type: 'bar',
                                data: borrowCounts,
          
                                itemStyle: { color: '#00a65a' }
                            }
                        ]
                    };
 tagBorrowChart.setOption(option);

                    // 更新排行表格
                    var tbody = $('#tagRankTable tbody');
 tbody.empty();
                    var sorted = result.data.slice().sort(function(a,b) { return b.borrowCount - a.borrowCount; });
 sorted.slice(0, 10).forEach(function(item, index) {
                        tbody.append('<tr><td>' + (index + 1) + '</td><td>' +
                            item.tagTypeName + '</td><td>' + item.borrowCount + '</td></tr>');
                    });
                }
            }
        });
    }

    // 用户借阅统计
    function loadUserBorrowChart() {
        $.ajax({
            url: contextPath + '/statistics/userBorrow',
            type: 'GET',
            success: function(result) {
                if (result.success && result.data) {
                   
                    var users = result.data.map(function(item) { return item.userName; });
                    var borrowTotals = result.data.map(function(item) { return item.borrowTotal; });

                    var option = {
                        tooltip: {
                 
                            trigger: 'axis',
                            axisPointer: { type: 'shadow' }
                        },
                        grid: {
       
                            left: '3%',
                            right: '4%',
                            bottom: '15%',
                    
                            containLabel: true
                        },
                        xAxis: {
                            type: 'category',
             
                            data: users,
                            axisLabel: {
                                rotate: 30,
                      
                            interval: 0
                            }
                        },
                        yAxis: {
            
                            type: 'value',
                            name: '借阅次数'
                        },
                        series: [{
     
                            name: '累计借阅',
                            type: 'bar',
                            data: borrowTotals,
                  
                            itemStyle: {
                                color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
                                    { offset: 0, color: '#83bff6' },
          
                                    { offset: 0.5, color: '#188df0' },
                                    { offset: 1, color: '#188df0' }
                            
                            ])
                            },
                            emphasis: {
                                itemStyle: {
      
                                    color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
                                        { offset: 0, color: '#2378f7' },
                   
                                        { offset: 0.7, color: '#2378f7' },
                                        { offset: 1, color: '#83bff6' }
                             
                            ])
                                }
                            }
                        }]
         
                    };
                    userBorrowChart.setOption(option);
 // 更新表格
                    var tbody = $('#userBorrowTable tbody');
 tbody.empty();
                    result.data.forEach(function(item) {
                        tbody.append('<tr><td>' + item.userName + '</td><td>' +
                            item.borrowTotal + '</td><td>' +
                            (item.borrowAvgDays ? item.borrowAvgDays.toFixed(1) : '0') + '</td><td>' +
   
                            item.currentBorrowed + '</td></tr>');
                    });
                }
            }
        });
    }

    // 星期高峰统计 (仅管理员)
    function loadWeekdayPeakChart() {
        $.ajax({
            url: contextPath + '/statistics/borrowPeak',
            type: 'GET',
            data: { type: 'weekday' },
            success: function(result) {
                if (result.success && result.data) {
  
                    var weekdays = result.data.map(function(item) { return item.weekdayName; });
                    var counts = result.data.map(function(item) { return item.count; });

                    var option = {
                        tooltip: 
 {
                            trigger: 'axis'
                        },
                        xAxis: {
                      
                            type: 'category',
                            data: weekdays
                        },
                        yAxis: {
               
                            type: 'value',
                            name: '借阅次数'
                        },
                        series: [{
        
                            data: counts,
                            type: 'bar',
                            itemStyle: {
                     
                                color: function(params) {
                                    var colorList = ['#f39c12', '#00a65a', '#00a65a', '#00a65a', '#00a65a', '#00a65a', '#f39c12'];
 return colorList[params.dataIndex];
                                }
                            }
                        }]
                    };
 weekdayPeakChart.setOption(option);
                }
            }
        });
    }

    // 月度统计 (仅管理员)
    function loadMonthlyChart() {
        var year = new Date().getFullYear();
 $.ajax({
            url: contextPath + '/statistics/monthlyBorrow',
            type: 'GET',
            data: { year: year },
            success: function(result) {
                if (result.success && result.data) {
                    var months 
 = result.data.map(function(item) { return item.month; });
                    var counts = result.data.map(function(item) { return item.count; });

                    var option = {
                        tooltip: {
                    
                            trigger: 'axis'
                        },
                        xAxis: {
                            type: 'category',
             
                            data: months
                        },
                        yAxis: {
                            type: 'value',
      
                            name: '借阅次数'
                        },
                        series: [{
                            
 data: counts,
                            type: 'line',
                            smooth: true,
                            areaStyle: {
            
                                color: 'rgba(0, 166, 90, 0.3)'
                            },
                            lineStyle: {
                   
                                color: '#00a65a'
                            },
                            itemStyle: {
                             
                                color: '#00a65a'
                            }
                        }]
                    };
 monthlyChart.setOption(option);
                }
            }
        });
    }

    // 出版社借阅统计 (仅管理员)
    function loadPressBorrowChart() {
        $.ajax({
            url: contextPath + '/statistics/pressBorrow',
            type: 'GET',
            success: function(result) {
                if (result.success && result.data) {
                  
                    var presses = result.data.slice(0, 15).map(function(item) { return item.pressName; });
                    var borrowCounts = result.data.slice(0, 15).map(function(item) { return item.borrowCount; });

                    var option = {
                        tooltip: {
              
                            trigger: 'axis',
                            axisPointer: { type: 'shadow' }
                        },
                        grid: {
    
                            left: '3%',
                            right: '4%',
                            bottom: '20%',
                 
                            containLabel: true
                        },
                        xAxis: {
                            type: 'category',
          
                            data: presses,
                            axisLabel: {
                                rotate: 45,
                   
                            interval: 0
                            }
                        },
                        yAxis: {
         
                            type: 'value',
                            name: '借阅次数'
                        },
                        series: [{
  
                            name: '借阅次数',
                            type: 'bar',
                            data: borrowCounts,
               
                            itemStyle: {
                                color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
                                    { offset: 0, color: '#f5af19' },
       
                                    { offset: 1, color: '#f12711' }
                                ])
                            }
      
                        }]
                    };
 pressBorrowChart.setOption(option);

                    // 更新表格
                    var tbody = $('#pressRankTable tbody');
 tbody.empty();
                    result.data.slice(0, 10).forEach(function(item) {
                        tbody.append('<tr><td>' + item.pressName + '</td><td>' +
                            item.bookCount + '</td><td>' + item.borrowCount + '</td><td>' +
                            (item.borrowRate ? item.borrowRate.toFixed(2) : '0') 
 + '</td></tr>');
                    });
                }
            }
        });
    }

    // 逾期图书列表 (仅管理员)
    function loadOverdueBooks() {
        $.ajax({
            url: contextPath + '/statistics/overdueBooks',
            type: 'GET',
            data: { type: 'current' },
            success: function(result) {
                if (result.success) {
    
                    var tbody = $('#overdueTable tbody');
                    tbody.empty();

                    if (result.data && result.data.length > 0) {
                        $('#overdueEmpty').hide();
          
                        $('#overdueTable').show();

                        result.data.forEach(function(item) {
                            var rowClass = item.overdueDays > 7 ? 'danger' : 'warning';
                        
                            tbody.append('<tr class="' + rowClass + '"><td>' + item.bookName + '</td><td>' +
                                (item.bookIsbn || '-') + '</td><td>' + item.borrower + '</td><td>' +
                                item.borrowTime + '</td><td>' + item.expectedReturnTime + '</td><td>' +
      
                                '<span class="label label-danger">' + item.overdueDays + '天</span></td><td>' +
                                item.status + '</td></tr>');
                        });
                    } else {
                        $('#overdueTable').hide();
 $('#overdueEmpty').show();
                    }
                }
            }
        });
    }

    // 导出数据
    function exportData(type) {
        var startDate = $('#startDate').val();
 var endDate = $('#endDate').val();

        var url = contextPath + '/statistics/exportCsv?type=' + type;
        if (startDate) url += '&startDate=' + startDate;
 if (endDate) url += '&endDate=' + endDate;

        window.location.href = url;
    }
</script>

</body>
</html>