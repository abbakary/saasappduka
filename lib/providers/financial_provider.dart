import 'package:flutter/material.dart';
import '../models/financial.dart';
import '../services/financial_service.dart';

class FinancialProvider with ChangeNotifier {
  final FinancialService _financialService = FinancialService();
  
  List<StaffSalary> _salaries = [];
  List<Expenditure> _expenditures = [];
  bool _isSalariesLoading = false;
  bool _isExpendituresLoading = false;
  String? _salaryError;
  String? _expenditureError;
  Map<String, dynamic>? _overview;
  bool _isOverviewLoading = false;
  String? _overviewError;

  List<StaffSalary> get salaries => _salaries;
  List<Expenditure> get expenditures => _expenditures;
  bool get isSalariesLoading => _isSalariesLoading;
  bool get isExpendituresLoading => _isExpendituresLoading;
  String? get salaryError => _salaryError;
  String? get expenditureError => _expenditureError;
  Map<String, dynamic>? get overview => _overview;
  bool get isOverviewLoading => _isOverviewLoading;
  String? get overviewError => _overviewError;

  // Salary Actions
  Future<void> fetchSalaries() async {
    _isSalariesLoading = true;
    _salaryError = null;
    notifyListeners();
    try {
      _salaries = await _financialService.getSalaries();
    } catch (e) {
      _salaryError = 'Imeshindwa kupakia mishahara';
    } finally {
      _isSalariesLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addSalary(Map<String, dynamic> salaryData) async {
    _isSalariesLoading = true;
    notifyListeners();
    try {
      await _financialService.addSalary(salaryData);
      await fetchSalaries();
      return true;
    } catch (e) {
      _salaryError = 'Imeshindwa kurekodi mshahara';
      return false;
    } finally {
      _isSalariesLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateSalary(String id, Map<String, dynamic> salaryData) async {
    _isSalariesLoading = true;
    notifyListeners();
    try {
      await _financialService.updateSalary(id, salaryData);
      await fetchSalaries();
      return true;
    } catch (e) {
      _salaryError = 'Imeshindwa kurekebisha mshahara';
      return false;
    } finally {
      _isSalariesLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteSalary(String id) async {
    _isSalariesLoading = true;
    notifyListeners();
    try {
      await _financialService.deleteSalary(id);
      await fetchSalaries();
      return true;
    } catch (e) {
      _salaryError = 'Imeshindwa kufuta mshahara';
      return false;
    } finally {
      _isSalariesLoading = false;
      notifyListeners();
    }
  }

  // Expenditure Actions
  Future<void> fetchExpenditures() async {
    _isExpendituresLoading = true;
    _expenditureError = null;
    notifyListeners();
    try {
      _expenditures = await _financialService.getExpenditures();
    } catch (e) {
      _expenditureError = 'Imeshindwa kupakia matumizi';
    } finally {
      _isExpendituresLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addExpenditure(Map<String, dynamic> expenditureData) async {
    _isExpendituresLoading = true;
    notifyListeners();
    try {
      await _financialService.addExpenditure(expenditureData);
      await fetchExpenditures();
      return true;
    } catch (e) {
      _expenditureError = 'Imeshindwa kurekodi matumizi';
      return false;
    } finally {
      _isExpendituresLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateExpenditure(String id, Map<String, dynamic> expenditureData) async {
    _isExpendituresLoading = true;
    notifyListeners();
    try {
      await _financialService.updateExpenditure(id, expenditureData);
      await fetchExpenditures();
      return true;
    } catch (e) {
      _expenditureError = 'Imeshindwa kurekebisha matumizi';
      return false;
    } finally {
      _isExpendituresLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteExpenditure(String id) async {
    _isExpendituresLoading = true;
    notifyListeners();
    try {
      await _financialService.deleteExpenditure(id);
      await fetchExpenditures();
      return true;
    } catch (e) {
      _expenditureError = 'Imeshindwa kufuta matumizi';
      return false;
    } finally {
      _isExpendituresLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchOverview({String period = 'this_month'}) async {
    _isOverviewLoading = true;
    _overviewError = null;
    notifyListeners();
    try {
      _overview = await _financialService.getFinanceOverview(period: period);
    } catch (e) {
      _overviewError = 'Imeshindwa kupakia mchanganuo wa fedha';
    } finally {
      _isOverviewLoading = false;
      notifyListeners();
    }
  }

  double getTotalExpenditure() {
    return _expenditures.fold(0.0, (sum, item) => sum + item.amount);
  }

  double get todayExpenditure {
    final now = DateTime.now();
    return _expenditures
        .where((e) => e.date.year == now.year && e.date.month == now.month && e.date.day == now.day)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get monthlyExpenditure {
    final now = DateTime.now();
    return _expenditures
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double getTotalSalaries() {
    return _salaries.fold(0.0, (sum, item) => sum + item.amount);
  }
}
